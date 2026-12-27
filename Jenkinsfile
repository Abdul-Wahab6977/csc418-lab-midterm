pipeline {
    agent any
    options { disableConcurrentBuilds() }
    triggers { githubPush() }
    environment { IMAGE_TAG = "${env.BUILD_NUMBER}" }

    stages {
        stage('Docker Check') {
            steps {
                sh 'docker version'
                sh 'docker compose version'
            }
        }
        stage('Build') {
            steps {
                sh 'docker build -t handly-portal:$IMAGE_TAG .'
            }
        }
        stage('Test with Docker') {
            steps {
                sh '''
                    rm -rf reports && mkdir -p reports
                    status=0
                    docker run --name handly-test-$BUILD_NUMBER handly-portal:$IMAGE_TAG npm run test:ci || status=$?
                    docker cp handly-test-$BUILD_NUMBER:/tmp/junit.xml reports/docker.xml
                    exit $status
                '''
            }
        }
        stage('Test with Compose') {
            steps {
                sh '''
                    status=0
                    docker compose run -T --name handly-compose-test-$BUILD_NUMBER test || status=$?
                    docker cp handly-compose-test-$BUILD_NUMBER:/tmp/junit.xml reports/compose.xml
                    exit $status
                '''
            }
        }
        stage('Deploy') {
            steps {
                sh 'docker compose up -d --no-build portal'
                sh 'docker tag handly-portal:$IMAGE_TAG handly-portal:latest'
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'reports/*.xml'
            sh 'docker rm -f handly-test-$BUILD_NUMBER handly-compose-test-$BUILD_NUMBER || true'
        }
    }
}