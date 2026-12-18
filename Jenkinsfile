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

        stage('Deploy to docker') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'deploy-key',
                                                   keyFileVariable: 'KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        SSH="ssh -i $KEY -o StrictHostKeyChecking=no"
                        SCP="scp -i $KEY -o StrictHostKeyChecking=no"

                        $SSH $SSH_USER@docker 'mkdir -p ~/myapp'
                        $SCP index.js index.test.js package.json Dockerfile $SSH_USER@docker:myapp/
                        $SSH $SSH_USER@docker 'cd ~/myapp \
                          && docker build -t myapp:latest . \
                          && (docker rm -f myapp 2>/dev/null; \
                              docker run -d --name myapp --restart unless-stopped -p 4444:4444 myapp:latest)'
                    '''
                }
            }
        }
        stage('Deploy to kubernetes') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'deploy-key',
                                                   keyFileVariable: 'KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        SSH="ssh -i $KEY -o StrictHostKeyChecking=no"
                        SCP="scp -i $KEY -o StrictHostKeyChecking=no"

                        docker build -t myapp:latest .
                        docker save myapp:latest | $SSH $SSH_USER@kubernetes 'sudo k3s ctr images import -'

                        $SCP k8s.yaml $SSH_USER@kubernetes:/tmp/k8s.yaml
                        $SSH $SSH_USER@kubernetes 'kubectl apply -f /tmp/k8s.yaml \
                          && kubectl rollout restart deployment/myapp \
                          && kubectl rollout status deployment/myapp --timeout=120s'
                    '''
                }
            }
        }
    }
}
