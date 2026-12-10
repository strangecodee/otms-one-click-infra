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
            stage('Validate & Auto-Bootstrap Buckets') {
                steps {
                    script {
                        EnvConfig.validate(params.ENV, params.ACTION)
                        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: config.awsCredsId ?: 'kubeclan-aws-oneclick']]) {
                            String accountId = sh(script: 'aws sts get-caller-identity --query Account --output text', returnStdout: true).trim()
                            String region    = env.AWS_DEFAULT_REGION

                            env.RESOLVED_STATE_BUCKET = (!params.TF_STATE_BUCKET || params.TF_STATE_BUCKET == 'auto')
                                ? "otms-tf-state-${accountId}-${region}"
                                : params.TF_STATE_BUCKET

                            env.RESOLVED_SSM_BUCKET = (!params.ANSIBLE_SSM_BUCKET || params.ANSIBLE_SSM_BUCKET == 'auto')
                                ? "otms-ansible-ssm-${accountId}-${region}"
                                : params.ANSIBLE_SSM_BUCKET

                            if (params.ACTION == 'apply') {
                                sh """
                                    for BKT in "${env.RESOLVED_STATE_BUCKET}" "${env.RESOLVED_SSM_BUCKET}"; do
                                        if ! aws s3api head-bucket --bucket "\${BKT}" 2>/dev/null; then
                                            echo "Creating bootstrap S3 bucket: \${BKT}"
                                            aws s3api create-bucket --bucket "\${BKT}" --region "${region}" --create-bucket-configuration LocationConstraint="${region}"
                                            aws s3api put-public-access-block --bucket "\${BKT}" --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
                                            aws s3api put-bucket-encryption --bucket "\${BKT}" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
                                        fi
                                    done
                                    aws s3api put-bucket-versioning --bucket "${env.RESOLVED_STATE_BUCKET}" --versioning-configuration Status=Enabled
                                """
                            }
                        }
                        echo "Running OTMS One-Click [${params.ACTION}] on [${params.ENV}] | State: ${env.RESOLVED_STATE_BUCKET} | SSM: ${env.RESOLVED_SSM_BUCKET}"
                    }
                }
            }

            stage('Terraform Provision') {
                when {
                    expression { params.ACTION in ['apply', 'destroy'] }
                }
                steps {
                    script {
                        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: config.awsCredsId ?: 'kubeclan-aws-oneclick']]) {
                            env.TF_OUTPUTS_JSON = groovy.json.JsonOutput.toJson(
                                tfStage(
                                    env        : params.ENV,
                                    action     : params.ACTION,
                                    region     : env.AWS_DEFAULT_REGION,
                                    stateBucket: env.RESOLVED_STATE_BUCKET,
                                    ssmBucket  : env.RESOLVED_SSM_BUCKET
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
                        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: config.awsCredsId ?: 'kubeclan-aws-oneclick']]) {
                            ansibleStage(
                                env      : params.ENV,
                                action   : params.ACTION,
                                region   : env.AWS_DEFAULT_REGION,
                                ssmBucket: env.RESOLVED_SSM_BUCKET,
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
