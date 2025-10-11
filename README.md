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

Step 1: Launch ec2 instance. t2.large since this project is resource heavy<br>

step 2: Choose an application to deploy. Ex: https://github.com/iam-veeramalla/Jenkins-Zero-To-Hero/tree/main/java-maven-sonar-argocd-helm-k8s/spring-boot-app<br>

step 3: Install and configure jenkins on ec2<br>
$ sudo apt update<br>
$ sudo apt install openjdk-17-jdk -y<br>
$ java -version<br>
$ curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2023.key | sudo tee \<br>
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null<br>
$ echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \<br>
  https://pkg.jenkins.io/debian binary/ | sudo tee \<br>
  /etc/apt/sources.list.d/jenkins.list > /dev/null<br>
$ sudo apt update<br>
$ sudo apt install jenkins<br>
open up port 8080 on the ec2 instance by adding inbound rule<br>
verify jenkins accessible on port 8080 - http:///<ec-2-instance-public-ip/>:8080<br>
install suggested plugins on jenkins<br>
jenkins now configured and ready for use<br>
![jenkins](jenkins-setup.png)

step 4: create a "pipeline from SCM" on jenkins
configured git source, but nothing to deploy yet
![git-source](git-source.png)

step 5: use docker containers as agents for jenkins pipeline
install "docker pipeline" plugin
we don't need to install plugin for maven as we can just use a docker image
install "sonarqube scanner"

step 6: install and configure sonarqube server on ec2 instance
$ sudo apt update
$ sudo apt install unzip -y
$ sudo adduser sonarqube
$ sudo mkdir /opt/sonarqube
$ cd /opt
$ sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-10.4.1.88267.zip
$ sudo unzip sonarqube-10.4.1.88267.zip
$ sudo mv sonarqube-10.4.1.88267/* /opt/sonarqube/
$ sudo chown -R sonarqube:sonarqube /opt/sonarqube
$ sudo chmod -R 775 /opt/sonarqube

# CRITICAL: Must run as sonarqube user, NOT root
$ sudo -u sonarqube /opt/sonarqube/bin/linux-x86-64/sonar.sh start

Ref: https://www.digitalocean.com/community/tutorials/how-to-ensure-code-quality-with-sonarqube-on-ubuntu-18-04

![sonarqube](sonarqube.png)

step 7: authenticate jenkins with Sonar
Sonarqube login > my account > security > generate Global Analysis token
Jenkins login > Manage jenkins > configure credentials > system > global credentials > add credentials > kind: Secret text

![sonar-creds](sonar-creds.png)

step 8: install docker
$ sudo apt update
$ sudo apt install docker.io

grant jenkins user and ubuntu user access to docker deamon
$ sudo su -
$ usermod -aG docker jenkins
$ usermod -aG docker ubuntu
$ systemctl restart docker

restart jenkins: http:///<ec2-public-ip/>:8080/restart

step 9: install and start local k8s cluster using minikube 
$ brew install minikube
$ minikube start --memory=4098 --driver=docker

step 10: install ArgoCD using operator
Ref: https://operatorhub.io/operator/argocd-operator
click on "install" for steps

step 11: create jenkins pipeline
add credentials using manage jenkins for dockerhub and github token

![pipeline](pipeline.png)

Deployment.yaml file successfully updated with latest image tag