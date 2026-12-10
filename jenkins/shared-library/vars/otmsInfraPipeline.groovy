import org.otms.EnvConfig

def call(Map config = [:]) {
    pipeline {
        agent any

        options {
            timestamps()
            disableConcurrentBuilds()
            buildDiscarder(logRotator(numToKeepStr: '20'))
        }

        environment {
            AWS_DEFAULT_REGION = "${config.region ?: 'ap-south-1'}"
        }

        stages {
            stage('Validate Inputs') {
                steps {
                    script {
                        EnvConfig.validate(params.ENV, params.ACTION)
                        echo "Running OTMS One-Click [${params.ACTION}] on [${params.ENV}] in ${env.AWS_DEFAULT_REGION}"
                    }
                }
            }

            stage('Terraform Provision') {
                when {
                    expression { params.ACTION in ['apply', 'destroy'] }
                }
                steps {
                    script {
                        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: config.awsCredsId ?: 'aws-otms-creds']]) {
                            env.TF_OUTPUTS_JSON = groovy.json.JsonOutput.toJson(
                                tfStage(
                                    env        : params.ENV,
                                    action     : params.ACTION,
                                    region     : env.AWS_DEFAULT_REGION,
                                    stateBucket: params.TF_STATE_BUCKET,
                                    ssmBucket  : params.ANSIBLE_SSM_BUCKET
                                )
                            )
                        }
                    }
                }
            }

            stage('Ansible Configure & Deploy (SSM)') {
                when {
                    expression { params.ACTION in ['apply', 'deploy-only'] }
                }
                steps {
                    script {
                        Map tfOut = env.TF_OUTPUTS_JSON ? new groovy.json.JsonSlurperClassic().parseText(env.TF_OUTPUTS_JSON) : [:]
                        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: config.awsCredsId ?: 'aws-otms-creds']]) {
                            ansibleStage(
                                env      : params.ENV,
                                action   : params.ACTION,
                                region   : env.AWS_DEFAULT_REGION,
                                ssmBucket: params.ANSIBLE_SSM_BUCKET,
                                tfOutputs: tfOut
                            )
                        }
                    }
                }
            }

            stage('Smoke Check') {
                when {
                    expression { params.ACTION == 'apply' }
                }
                steps {
                    script {
                        Map tfOut = new groovy.json.JsonSlurperClassic().parseText(env.TF_OUTPUTS_JSON)
                        if (tfOut.albDns) {
                            sh "curl -fsS -o /dev/null -w '%{http_code}\\n' http://${tfOut.albDns}/ || true"
                            echo "OTMS ALB URL: http://${tfOut.albDns}"
                        }
                    }
                }
            }
        }
    }
}

