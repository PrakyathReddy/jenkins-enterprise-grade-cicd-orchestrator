# Jenkins pipeline for java based application using Maven, SonarQube, ArgoCD, Helm and Kubernetes

### Continuous Integration (CI)
Source code (on github):
1. hosts a java application
2. webhook triggered everytime a pull request is raised
3. jenkins triggers pipeline

Maven:
1. build the application
2. run unit tests
3. static code analysis
4. create alerts for failures

Sonarqube: 
1. code smells
2. check for security vulnerabilities

Create docker image:
1. run docker build
2. push to docker registry - dockerhub.io

### Continuous Delivery (CD)
Argo Image updater (k8s controller):
1. continuously monitoring the container registry
2. updating the github repository where yaml files are stored

Argo CD (k8s controller):
1. continuously monitors the git repo
2. if changes detected in deploy.yaml/helm charts/etc., deployed to k8s cluster
3. makes sure state in k8s cluster is maintained exactly as per git

![architecture](CI-CD_pipeline.jpg)

## Detailed steps followed

Step 1: Launch ec2 instance. t2.large since this project is resource heavy

Step 2: Choose an application to deploy. Ex: https://github.com/iam-veeramalla/Jenkins-Zero-To-Hero/tree/main/java-maven-sonar-argocd-helm-k8s/spring-boot-app

Step 3: 