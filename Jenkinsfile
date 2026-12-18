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

        stage('Deploy to target') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'deploy-key',
                                                   keyFileVariable: 'KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        SSH="ssh -i $KEY -o StrictHostKeyChecking=no"
                        SCP="scp -i $KEY -o StrictHostKeyChecking=no"

                        $SSH $SSH_USER@target 'sudo mkdir -p /opt/myapp && sudo chown $USER /opt/myapp'
                        $SCP index.js package.json myapp.service $SSH_USER@target:/opt/myapp/
                        $SSH $SSH_USER@target 'cd /opt/myapp && npm install --omit=dev \
                          && sudo mv myapp.service /etc/systemd/system/myapp.service \
                          && sudo systemctl daemon-reload \
                          && sudo systemctl enable myapp \
                          && sudo systemctl restart myapp'
                    '''
                }
            }
        }
    }
}
