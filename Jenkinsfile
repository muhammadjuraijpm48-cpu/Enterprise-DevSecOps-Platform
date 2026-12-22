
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
    catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --user $(id -u):$(id -g) -e HOME=/tmp \
          -w "$WORKSPACE" \
          aquasec/trivy:0.69.3 \
          config --severity HIGH,CRITICAL --exit-code 1 ./terraform
      '''
    }
  }
}
stage('Storefront Dependency Scan') {
  steps {
    catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --user $(id -u):$(id -g) -e HOME=/tmp \
          -e TRIVY_CACHE_DIR=/var/jenkins_home/.trivy-cache \
          -w "$WORKSPACE" \
          aquasec/trivy:0.69.3 \
          fs --scanners vuln --severity HIGH,CRITICAL --exit-code 1 \
          agilo-fashion-starter/storefront/yarn.lock
      '''
    }
  }
}

  stage('Storefront Build') {
  steps {
    withCredentials([string(credentialsId: 'medusa-publishable-key', variable: 'MEDUSA_PK')]) {
      sh '''
        docker run --rm --volumes-from devsecops-jenkins \
          --network container:sofa-medusa-backend \
          --user $(id -u):$(id -g) \
          -e HOME=/tmp \
          -e YARN_CACHE_FOLDER=/var/jenkins_home/.yarn-cache-storefront \
          -e NEXT_TELEMETRY_DISABLED=1 \
          -e NEXT_PUBLIC_MEDUSA_BACKEND_URL=http://localhost:9000 \
          -e NEXT_PUBLIC_MEDUSA_PUBLISHABLE_KEY="$MEDUSA_PK" \
          -e NEXT_PUBLIC_BASE_URL=http://localhost:8000 \
          -e NEXT_PUBLIC_DEFAULT_REGION=dk \
          -w "$WORKSPACE/agilo-fashion-starter/storefront" \
          node:24-bookworm-slim \
          bash -c "corepack yarn install && corepack yarn build"
      '''
    }
  }
}          
 
stage('Docker Image Build') {
  steps {
    withCredentials([string(credentialsId: 'medusa-publishable-key', variable: 'MEDUSA_PK')]) {
      sh '''
        export DOCKER_BUILDKIT=0
        docker build --pull -t enterprise-devsecops/medusa:ci agilo-fashion-starter/medusa
        docker build --pull \
          --network container:sofa-medusa-backend \
          --build-arg NEXT_PUBLIC_MEDUSA_BACKEND_URL=http://localhost:9000 \
          --build-arg NEXT_PUBLIC_MEDUSA_PUBLISHABLE_KEY="$MEDUSA_PK" \
          --build-arg NEXT_PUBLIC_BASE_URL=http://localhost:8000 \
          --build-arg NEXT_PUBLIC_DEFAULT_REGION=dk \
          -t enterprise-devsecops/storefront:ci \
          agilo-fashion-starter/storefront
      '''
    }
  }
}

stage('Docker Image Scan') {
  steps {
    catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
      sh '''
        RC=0
        for img in medusa storefront; do
          docker save enterprise-devsecops/$img:ci -o "$WORKSPACE/$img-image.tar"
          docker run --rm --volumes-from devsecops-jenkins \
            --user $(id -u):$(id -g) -e HOME=/tmp \
            -e TRIVY_CACHE_DIR=/var/jenkins_home/.trivy-cache \
            -w "$WORKSPACE" \
            aquasec/trivy:0.69.3 \
            image --input "$img-image.tar" --scanners vuln \
            --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 || RC=1
          rm -f "$WORKSPACE/$img-image.tar"
        done
        exit $RC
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

