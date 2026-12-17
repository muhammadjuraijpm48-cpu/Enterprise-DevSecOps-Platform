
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
stage('Secret Scan (Gitleaks)') {
  steps {
    catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --user $(id -u):$(id -g) \
          -w "$WORKSPACE" \
          zricethezav/gitleaks:latest \
          detect --source . --redact --verbose
      '''
    }
  }
}
        stage('Medusa Backend Build') {
  steps {
    sh '''
      docker run --rm --volumes-from devsecops-jenkins \
        --user $(id -u):$(id -g) -e HOME=/tmp \
        -e YARN_GLOBAL_FOLDER=/var/jenkins_home/.yarn-global \
        -w "$WORKSPACE/agilo-fashion-starter/medusa" \
        node:24-bookworm-slim \
        bash -c "corepack yarn install && corepack yarn build"
    '''
  }
}
stage('Dependency Audit') {
  steps {
    catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --user $(id -u):$(id -g) -e HOME=/tmp \
          -w "$WORKSPACE/agilo-fashion-starter/medusa" \
          node:24-bookworm-slim \
          bash -c "corepack yarn npm audit --severity high"
      '''
    }
  }
}
stage('Terraform Security Scan') {
  steps {
    catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --user $(id -u):$(id -g) -e HOME=/tmp \
          -w "$WORKSPACE" \
          aquasec/trivy:latest \
          config --severity HIGH,CRITICAL --exit-code 1 ./terraform
      '''
    }
  }
}
        stage('Pipeline Success') {
            steps {
                echo 'Jenkins and Docker integration successful!'
            }
        }
    }
}

