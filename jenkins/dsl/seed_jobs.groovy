// Jenkins Job DSL Seed Script
// Run this from a Jenkins Seed Job (Process Job DSLs) to auto-create all OTMS One-Click pipelines.

folder('Kubeclan_All_Sprint_Demo') {
    displayName('Kubeclan_All_Sprint_Demo')
    description('Automated Terraform + Ansible (SSM) One-Click pipelines for OTMS on AWS Mumbai (ap-south-1)')
}

def environments = ['dev', 'staging', 'prod']
def infraRepoUrl = 'https://github.com/strangecodee/otms-one-click-infra.git'

environments.each { envName ->
    pipelineJob("Kubeclan_All_Sprint_Demo/otms-${envName}-one-click") {
        description("One-Click Provision, Configure & Deploy OTMS [${envName}] on AWS (ap-south-1)")

        parameters {
            choiceParam('ENV', [envName], 'Target environment')
            choiceParam('ACTION', ['apply', 'deploy-only', 'destroy'], 'apply = Terraform + Ansible | deploy-only = Ansible app rollout | destroy = Tear down infra')
            stringParam('TF_STATE_BUCKET', 'otms-tf-state-<ACCOUNT_ID>-ap-south-1', 'S3 bucket from terraform/bootstrap')
            stringParam('ANSIBLE_SSM_BUCKET', 'otms-ansible-ssm-<ACCOUNT_ID>-ap-south-1', 'S3 bucket from terraform/bootstrap for Ansible SSM')
        }

        definition {
            cpsScm {
                scm {
                    git {
                        remote {
                            url(infraRepoUrl)
                        }
                        branch('*/main')
                    }
                }
                scriptPath('Jenkinsfile')
            }
        }
    }
}

