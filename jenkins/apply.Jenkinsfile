pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'prod'], description: 'Environment to apply')
        choice(name: 'STACK', choices: ['terraform/env_setup'], description: 'Terraform folder to apply')
    }

    environment {
        VAR_FILE = "workspace_vars/${params.ENVIRONMENT}.tfvars"
    }

    stages {
        stage('Plan') {
            steps {
                dir(params.STACK) {
                    sh 'terraform init -input=false -var-file="$VAR_FILE"'
                    sh 'terraform workspace select -or-create "$ENVIRONMENT"'
                    sh 'terraform plan -input=false -var-file="$VAR_FILE" -out=tfplan'
                }
            }
        }

        stage('Approve') {
            steps {
                input message: "Apply ${params.ENVIRONMENT} in ${params.STACK}?", ok: 'Apply'
            }
        }

        stage('Apply') {
            steps {
                dir(params.STACK) {
                    sh 'terraform apply -input=false tfplan'
                }
            }
        }
    }
}
