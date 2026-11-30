pipeline {
    agent any

    // Check GitHub every minute; if there is a new commit, run the pipeline
    triggers {
        pollSCM('* * * * *')
    }

    // Run only one build at a time, so two builds never fight over the same containers
    options {
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME     = 'learnspace'
        CONTAINER_NAME = 'learnspace-app'
        TEST_CONTAINER = "learnspace-test-${env.BUILD_NUMBER}"   // unique name per build
        APP_PORT       = '8000'      // website -> http://localhost:8000
    }

    stages {

        stage('1. Checkout code') {
            steps {
                checkout scm
            }
        }

        stage('2. Syntax check') {
            steps {
                //  - htmlhint     : checks HTML (e.g. a missing closing tag)
                //  - node --check : checks JavaScript syntax
                sh 'htmlhint website/index.html'
                sh 'node --check website/script.js'
            }
        }

        stage('3. Build Docker image') {
            steps {
                // Two tags: the build number (e.g. learnspace:7) and "latest"
                sh 'docker build --build-arg BUILD_NUMBER=$BUILD_NUMBER -t $IMAGE_NAME:$BUILD_NUMBER -t $IMAGE_NAME:latest .'
            }
        }

        stage('4. Test the container') {
            steps {
                // Start the new image as a test container and check the page from inside it
                sh '''
                  docker rm -f $TEST_CONTAINER || true
                  docker run -d --name $TEST_CONTAINER $IMAGE_NAME:$BUILD_NUMBER
                  sleep 3
                  docker exec $TEST_CONTAINER wget -qO- http://127.0.0.1/ | grep -q "LearnSpace"
                  docker exec $TEST_CONTAINER wget -qO- http://127.0.0.1/ | grep -q "Build #$BUILD_NUMBER"
                  echo "Smoke test passed: website loads and shows Build #$BUILD_NUMBER"
                '''
            }
        }

        stage('5. Deploy') {
            steps {
                // Only reached if every stage above passed
                sh '''
                  docker rm -f $CONTAINER_NAME || true
                  docker run -d --name $CONTAINER_NAME -p $APP_PORT:80 --restart always $IMAGE_NAME:$BUILD_NUMBER
                '''
            }
        }

        stage('6. Clean up old images') {
            steps {
                // Remove unused image layers so the disk doesn't fill up
                sh 'docker image prune -f'
            }
        }
    }

    post {
        always {
            // Clean up the test container whether the build passed or failed
            sh 'docker rm -f $TEST_CONTAINER || true'
        }
        success { echo "Build #${env.BUILD_NUMBER} tested and deployed! Open http://localhost:8000" }
        failure { echo 'Pipeline failed. The old website is still running and was NOT replaced.' }
    }
}
