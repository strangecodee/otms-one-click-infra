def call(Map cfg = [:]) {
    String envName   = cfg.env ?: 'dev'
    String action    = cfg.action ?: 'apply'
    String step      = cfg.step ?: 'run'
    String tags      = cfg.tags ?: ''
    String region    = cfg.region ?: 'ap-south-1'
    String ssmBucket = cfg.ssmBucket

    String playbook = (action == 'deploy-only') ? 'playbooks/deploy.yml' : 'playbooks/site.yml'
    String tagFlags = tags ? "--tags ${tags}" : ''

    dir('ansible') {
        if (step == 'prep') {
            sh 'ansible-galaxy collection install -r requirements.yml'
            withEnv(["AWS_DEFAULT_REGION=${region}"]) {
                sh """
                    echo "Waiting for OTMS EC2 instances to come Online in AWS SSM..."
                    for i in \$(seq 1 18); do
                        ONLINE_COUNT=\$(aws ssm describe-instance-information \
                          --filters "Key=PingStatus,Values=Online" \
                          --query "length(InstanceInformationList)" --output text)
                        echo "SSM Online instances: \${ONLINE_COUNT} (attempt \${i}/18)"
                        if [ "\${ONLINE_COUNT}" -ge 8 ]; then
                            break
                        fi
                        sleep 10
                    done
                """
            }
            return
        }

        withEnv([
            "AWS_DEFAULT_REGION=${region}",
            "OTMS_ENV=${envName}",
            "ANSIBLE_SSM_BUCKET=${ssmBucket}"
        ]) {
            sh "ansible-playbook -i inventory/aws_ec2.yml -e \"ansible_aws_ssm_bucket_name=${ssmBucket}\" ${tagFlags} ${playbook}"
        }
    }
}
