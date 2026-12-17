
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
      docker run --rm --volumes-from devsecops-jenkins \
        --user $(id -u):$(id -g) -e HOME=/tmp \
        -w "$WORKSPACE/agilo-fashion-starter/medusa" \
        node:24-bookworm-slim \
        bash -c "corepack yarn install && corepack yarn build"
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

