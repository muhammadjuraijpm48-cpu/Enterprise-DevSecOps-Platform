pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Starting DevSecOps Pipeline'
                echo 'Jenkins is ready to fetch source code'
            }
        }

        stage('Docker Verification') {
            steps {
                sh 'docker --version'
                sh 'docker ps'
            }
        }

        stage('Pipeline Success') {
            steps {
                echo 'Jenkins and Docker integration successful!'
            }
        }
    }
}
