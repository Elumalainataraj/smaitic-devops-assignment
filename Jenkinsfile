pipeline {
    agent any
    options {
        timestamps()
        buildDiscarder(
            logRotator(
                numToKeepStr: '10',
                artifactNumToKeepStr: '5'
            )
        )
    }
    environment {
        //Based on assignment variable name is given.
        MARS_APP_NAME = "nodejs-api"
        EARTH_IMAGE_NAME = "nodejs-api"
        JUPITER_IMAGE_TAG = "${BUILD_NUMBER}"
        VENUS_DOCKER_REGISTRY = "docker.io/smaitic-devops"
        SATURN_HELM_RELEASE = "nodejs-api"
        NEPTUNE_NAMESPACE = "production"
        URANUS_STORAGE_ACCOUNT = "smaiticstorage"
        MERCURY_ARTIFACT_CONTAINER = "artifacts"
        PLUTO_BACKUP_CONTAINER = "deployment-backups"
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'chmod +x scripts/*.sh'
                echo "Code checked out - Build #${BUILD_NUMBER}"
            }
        }
        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
            }
        }
        stage('Build Application') {
            steps {
                sh 'npm run build'
            }
        }
        stage('Run Unit Tests') {
            steps {
                sh 'npm test'
            }
        }
        stage('Create Artifact') {
            steps {
                sh """
                mkdir -p artifacts
                tar -czf artifacts/application-${BUILD_NUMBER}.tar.gz \
                --exclude=node_modules \
                --exclude=.git \
                --exclude=artifacts \
                .
                """
                echo "Application artifact created"
            }
        }
        stage('Upload Artifact To Azure Storage') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'azure-storage-key',
                        variable: 'AZURE_STORAGE_KEY'
                    )
                ]) {
                    sh """
                    az storage blob upload \
                    --account-name ${URANUS_STORAGE_ACCOUNT} \
                    --account-key ${AZURE_STORAGE_KEY} \
                    --container-name ${MERCURY_ARTIFACT_CONTAINER} \
                    --file artifacts/application-${BUILD_NUMBER}.tar.gz \
                    --name application-${BUILD_NUMBER}.tar.gz
                    """
                }
            }
        }
        stage('Build Docker Image') {
            steps {
                sh """
                docker build \
                -t ${VENUS_DOCKER_REGISTRY}/${EARTH_IMAGE_NAME}:${JUPITER_IMAGE_TAG} \
                -t ${VENUS_DOCKER_REGISTRY}/${EARTH_IMAGE_NAME}:latest \
                .
                """
            }
        }
        stage('Container Security Scan') {
            steps {
                sh """
                trivy image \
                --exit-code 1 \
                --severity HIGH,CRITICAL \
                --no-progress \
                ${VENUS_DOCKER_REGISTRY}/${EARTH_IMAGE_NAME}:${JUPITER_IMAGE_TAG}
                """
            }
        }
        stage('Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'docker-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh """
                    echo "${DOCKER_PASS}" | docker login \
                    ${VENUS_DOCKER_REGISTRY} \
                    -u ${DOCKER_USER} \
                    --password-stdin
                    docker push \
                    ${VENUS_DOCKER_REGISTRY}/${EARTH_IMAGE_NAME}:${JUPITER_IMAGE_TAG}
                    docker push \
                    ${VENUS_DOCKER_REGISTRY}/${EARTH_IMAGE_NAME}:latest
                    """
                }
            }
        }
        stage('Backup Current Deployment') {
            steps {
                sh './scripts/application-backup.sh'
            }
        }
        stage('Helm Validation') {
            steps {
                sh """
                helm lint helm/
                helm template \
                ${SATURN_HELM_RELEASE} \
                helm/ \
                --namespace ${NEPTUNE_NAMESPACE} \
                > /dev/null
                """
            }
        }
        stage('Deploy Application') {
            steps {
                sh "./scripts/deploy.sh ${BUILD_NUMBER}"
            }
        }
        stage('Smoke Test') {
            steps {
                sh './scripts/smoke-test.sh'
            }
        }
        stage('Health Check') {
            steps {
                sh './scripts/health-check.sh'
            }
        }
    }
    post {
        success {
            archiveArtifacts(
                artifacts: 'artifacts/*.tar.gz',
                allowEmptyArchive: true
            )
            echo "Deployment #${BUILD_NUMBER} completed successfully"
        }
        failure {
            echo "Deployment failed - rollback initiated"
            sh './scripts/rollback.sh'
        }
        always {
            cleanWs()
            echo "Pipeline completed - Build #${BUILD_NUMBER}"
        }
    }
}
