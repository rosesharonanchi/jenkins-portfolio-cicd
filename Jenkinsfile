
pipeline {
    agent any
    environment {
        IMAGE_NAME = 'rosesharon/jenkins-portfolio-cicd'
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out portfolio from GitHub'
                checkout scm
            }
        }

        stage('Test Portfolio') {
            steps {
                echo 'Testing portfolio structure'
                sh 'sh test.sh'
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building portfolio Docker image'

                sh '''
                    docker build \
                    -t "$IMAGE_NAME:$BUILD_NUMBER" \
                    -t "$IMAGE_NAME:latest" .
                '''
            }
        }

        stage('Test Docker Image') {
            steps {
                echo 'Testing Nginx configuration'

                sh '''
                    docker run --rm \
                    --entrypoint nginx \
                    "$IMAGE_NAME:$BUILD_NUMBER" -t
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" |
                        docker login -u "$DOCKERHUB_USER" --password-stdin

                        docker push "$IMAGE_NAME:$BUILD_NUMBER"
                        docker push "$IMAGE_NAME:latest"

                        docker logout
                    '''
                }
            }
        }
    }

   
post {
    success {
        echo 'Portfolio pipeline completed successfully!'

        withCredentials([
            string(credentialsId: 'slack-webhook', variable: 'SLACK_WEBHOOK')
        ]) {
            sh '''
                set +x

                curl -fsS -X POST \
                    -H 'Content-type: application/json' \
                    --data '{"text":"SUCCESS: '"$JOB_NAME"' Build #'"$BUILD_NUMBER"' completed successfully. '"$BUILD_URL"'"}' \
                    "$SLACK_WEBHOOK" \
                    || echo "Slack notification could not be delivered"
            '''
        }
    }

    failure {
        echo 'Portfolio pipeline failed!'

        withCredentials([
            string(credentialsId: 'slack-webhook', variable: 'SLACK_WEBHOOK')
        ]) {
            sh '''
                set +x

                curl -fsS -X POST \
                    -H 'Content-type: application/json' \
                    --data '{"text":"FAILED: '"$JOB_NAME"' Build #'"$BUILD_NUMBER"' failed. Check '"$BUILD_URL"'"}' \
                    "$SLACK_WEBHOOK" \
                    || echo "Slack notification could not be delivered"
            '''
        }
    }
}

}
