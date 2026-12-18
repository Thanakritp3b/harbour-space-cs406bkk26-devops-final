pipeline {
    agent any

    stages {
        stage('Unit test') {
            steps {
                sh '''
                    docker run --rm \
                      -u $(id -u):$(id -g) \
                      -e HOME=/tmp \
                      -v "$PWD":/app -w /app \
                      node:24 sh -c "npm install && npm test"
                '''
            }
        }
    }
}
