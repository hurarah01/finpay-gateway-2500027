pipeline {
    agent any

    environment {
        ROLL_ID        = "2500027"
        PROJECT_KEY    = "FinPay_${ROLL_ID}"
        IMAGE_NAME     = "finpay-gateway-${ROLL_ID}:latest"
        CONTAINER_NAME = "finpay-deploy-${ROLL_ID}"
        SONAR_URL      = "http://localhost:9000"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Validation') {
            steps {
                sh '''
                    test -f config/gateway.json
                    python3 -m json.tool config/gateway.json > /dev/null
                '''
            }
        }

        stage('SonarQube Security Scan') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh '''
                        sonar-scanner \
                          -Dsonar.projectKey=${PROJECT_KEY} \
                          -Dsonar.sources=. \
                          -Dsonar.host.url=${SONAR_URL} \
                          -Dsonar.login=${SONAR_TOKEN}
                    '''
                }
            }
        }

        stage('Quality Gate Enforcement') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Docker Build & Deploy') {
            steps {
                sh '''
                    docker build -t ${IMAGE_NAME} .
                    docker rm -f ${CONTAINER_NAME} || true
                    docker run -d --name ${CONTAINER_NAME} --restart unless-stopped -p 8082:80 ${IMAGE_NAME}
                '''
            }
        }
    }
}
