
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Starting DevSecOps Pipeline'
            }
        }

        stage('Docker Verification') {
            steps {
                sh 'docker --version'
                sh 'docker ps'
            }
        }

        stage('Medusa Backend Build') {
            steps {
                sh '''
                    docker run --rm \
                    -v "$WORKSPACE/agilo-fashion-starter/medusa:/app" \
                    -w /app \
                    node:24-bookworm-slim \
                    bash -c "corepack enable && yarn install && yarn build"
                '''
            }
        }

        stage('Pipeline Success') {
            steps {
                echo 'Jenkins and Docker integration successful!'
            }
        }
    }
}

