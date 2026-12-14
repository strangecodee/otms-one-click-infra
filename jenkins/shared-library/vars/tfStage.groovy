import org.otms.EnvConfig

def call(Map cfg = [:]) {
    String envName  = cfg.env ?: 'dev'
    String action   = cfg.action ?: 'apply'
    String step     = cfg.step ?: 'all'
    String region   = cfg.region ?: 'ap-south-1'
    String stateBkt = cfg.stateBucket
    String ssmBkt   = cfg.ssmBucket ?: ''
    String tfDir    = "terraform/environments/${envName}"
    String planFile = "tfplan-${envName}"
    String varFlags = ssmBkt ? "-var=\"ansible_ssm_bucket_name=${ssmBkt}\"" : ''

    dir(tfDir) {
        if (step == 'init') {
            sh """
                if [ ! -d ".terraform" ]; then
                    terraform init \
                      -backend-config="bucket=${stateBkt}" \
                      -backend-config="key=${envName}/terraform.tfstate" \
                      -backend-config="region=${region}" \
                      -backend-config="use_lockfile=true" \
                      -backend-config="encrypt=true"
                else
                    echo "Skipping terraform init (.terraform already initialized in workspace)"
                fi
                terraform fmt -check -recursive ../../
                terraform validate
            """
            return [:]
        }

        if (step == 'plan') {
            if (action == 'destroy') {
                sh "terraform plan -destroy ${varFlags} -out=${planFile}"
            } else {
                sh "terraform plan ${varFlags} -out=${planFile}"
            }
            return [:]
        }

        if (step == 'apply') {
            if (EnvConfig.requiresApproval(envName, action)) {
                input message: "Approve Terraform ${action.toUpperCase()} for '${envName}'?", ok: "Proceed"
            }

            sh "terraform apply -auto-approve ${planFile}"

            if (action == 'apply') {
                return [
                    albDns: sh(script: "terraform output -raw alb_dns_name", returnStdout: true).trim()
                ]
            }
        }
    }
    return [:]
}
