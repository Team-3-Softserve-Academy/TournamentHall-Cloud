pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'prod'], description: 'Environment to DESTROY')
        choice(name: 'STACK', choices: ['terraform/env_setup'], description: 'Terraform folder to DESTROY')
        string(name: 'CONFIRM', description: 'Type the environment name again to confirm')
    }

    environment {
        VAR_FILE = "workspace_vars/${params.ENVIRONMENT}.tfvars"
    }

    stages {
        stage('Check') {
            steps {
                script {
                    if (params.STACK != 'terraform/env_setup') { error 'Only env_setup folders can be destroyed' }
                    if (params.CONFIRM != params.ENVIRONMENT) { error 'CONFIRM does not match ENVIRONMENT' }
                }
                dir(params.STACK) {
                    sh 'test -f "$VAR_FILE" || { echo "Missing $VAR_FILE"; exit 1; }'
                }
            }
        }

        stage('Plan destroy') {
            steps {
                dir(params.STACK) {
                    sh 'terraform init -input=false -var-file="$VAR_FILE"'
                    sh 'terraform workspace select "$ENVIRONMENT"'
                    sh 'terraform plan -destroy -input=false -var-file="$VAR_FILE" -out=tfplan'
                }
            }
        }

        stage('Approve') {
            steps {
                input message: "Destroy ${params.ENVIRONMENT} in ${params.STACK}?", ok: 'Destroy'
            }
        }

        stage('Destroy') {
            steps {
                dir(params.STACK) {
                    sh 'terraform apply -input=false tfplan'
                }
            }
        }
    }
}
