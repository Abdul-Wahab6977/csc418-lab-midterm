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
        stage('Push Image') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        set +x
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker tag handly-portal:$IMAGE_TAG $DH_USER/handly-portal:$GIT_COMMIT
                        docker push $DH_USER/handly-portal:$GIT_COMMIT
                        docker logout
                    '''
                }
            }
        }
        stage('Health Check') {
            steps {
                sh '''
                    state=starting
                    for i in $(seq 1 30); do
                        state=$(docker inspect --format '{{.State.Health.Status}}' $(docker compose ps -q portal))
                        [ "$state" = healthy ] && break
                        sleep 2
                    done
                    [ "$state" = healthy ]
                    docker compose exec -T portal wget -qO- http://127.0.0.1:3000/api/health
                '''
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