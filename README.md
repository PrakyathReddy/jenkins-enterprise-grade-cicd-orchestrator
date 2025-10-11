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

#### Step 1: Launch ec2 instance. t2.large since this project is resource heavy<br>

#### step 2: Choose an application to deploy. Ex: https://github.com/iam-veeramalla/Jenkins-Zero-To-Hero/tree/main/java-maven-sonar-argocd-helm-k8s/spring-boot-app<br>

#### step 3: Install and configure jenkins on ec2<br>
$ sudo apt update<br>
$ sudo apt install openjdk-17-jdk -y<br>
$ java -version<br>
$ curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2023.key | sudo tee \ <br>
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null<br>
$ echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] <br>
  https://pkg.jenkins.io/debian binary/ | sudo tee \ <br>
  /etc/apt/sources.list.d/jenkins.list > /dev/null<br>
$ sudo apt update<br>
$ sudo apt install jenkins<br>
open up port 8080 on the ec2 instance by adding inbound rule <br>
verify jenkins accessible on port 8080 - http://\<ec-2-instance-public-ip\>:8080 <br>
install suggested plugins on jenkins <br>
jenkins now configured and ready for use <br>
![jenkins](jenkins-setup.png)

#### step 4: create a "pipeline from SCM" on jenkins
configured git source, but nothing to deploy yet <br>
![git-source](git-source.png)

#### step 5: use docker containers as agents for jenkins pipeline
install "docker pipeline" plugin <br>
we don't need to install plugin for maven as we can just use a docker image <br>
install "sonarqube scanner" <br>

#### step 6: install and configure sonarqube server on ec2 instance
$ sudo apt update <br>
$ sudo apt install unzip -y <br>
$ sudo adduser sonarqube <br>
$ sudo mkdir /opt/sonarqube <br>
$ cd /opt <br>
$ sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-10.4.1.88267.zip <br>
$ sudo unzip sonarqube-10.4.1.88267.zip <br>
$ sudo mv sonarqube-10.4.1.88267/* /opt/sonarqube/ <br>
$ sudo chown -R sonarqube:sonarqube /opt/sonarqube <br>
$ sudo chmod -R 775 /opt/sonarqube <br>

note: Must run as sonarqube user, NOT root <br>
$ sudo -u sonarqube /opt/sonarqube/bin/linux-x86-64/sonar.sh start <br>

Ref: https://www.digitalocean.com/community/tutorials/how-to-ensure-code-quality-with-sonarqube-on-ubuntu-18-04

![sonarqube](sonarqube.png)

#### step 7: authenticate jenkins with Sonar
Sonarqube login > my account > security > generate Global Analysis token <br>
Jenkins login > Manage jenkins > configure credentials > system > global credentials > add credentials > kind: Secret text <br>

![sonar-creds](sonar-creds.png)

#### step 8: install docker
$ sudo apt update <br>
$ sudo apt install docker.io <br>

grant jenkins user and ubuntu user access to docker deamon <br>
$ sudo su - <br>
$ usermod -aG docker jenkins <br>
$ usermod -aG docker ubuntu <br>
$ systemctl restart docker <br>

restart jenkins: http:///<ec2-public-ip/>:8080/restart <br>

#### step 9: install and start local k8s cluster using minikube 
$ brew install minikube <br>
$ minikube start --memory=4098 --driver=docker <br>

#### step 10: install ArgoCD using operator
Ref: https://operatorhub.io/operator/argocd-operator <br>
click on "install" for steps <br>

#### step 11: create jenkins pipeline
add credentials using manage jenkins for dockerhub and github token <br>

![pipeline](pipeline.png)

Deployment.yaml file successfully updated with latest image tag <br>

#### step 12: create ArgoCD controller 
Ref: https://argocd-operator.readthedocs.io/en/latest/usage/basics/ <br>
on local machine, or where minikube is running: <br>
create manifest file using above above template <br>

jenkins-enterprise-grade-cicd-orchestrator $ vi argocd-basic.yaml <br>
jenkins-enterprise-grade-cicd-orchestrator $ k apply -f argocd-basic.yaml  <br>
Warning: ArgoCD v1alpha1 version is deprecated and will be converted to v1beta1 automatically. Moving forward, please use v1beta1 as the ArgoCD API version. <br>
argocd.argoproj.io/example-argocd created <br>

                                                                                                                      
jenkins-enterprise-grade-cicd-orchestrator $ k get svc <br>
NAME                            TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)             AGE <br>
example-argocd-metrics          ClusterIP   10.99.186.121    <none>        8082/TCP            2m26s <br>
example-argocd-redis            ClusterIP   10.100.11.130    <none>        6379/TCP            2m26s <br>
example-argocd-repo-server      ClusterIP   10.101.87.166    <none>        8081/TCP,8084/TCP   2m26s <br>
example-argocd-server           ClusterIP   10.98.148.217    <none>        80/TCP,443/TCP      2m26s <br>
example-argocd-server-metrics   ClusterIP   10.111.167.222   <none>        8083/TCP            2m26s <br>
kubernetes                      ClusterIP   10.96.0.1        <none>        443/TCP             10h <br>

jenkins-enterprise-grade-cicd-orchestrator $ k get pods <br>
NAME                                         READY   STATUS    RESTARTS   AGE <br>
example-argocd-application-controller-0      1/1     Running   0          2m30s <br>
example-argocd-redis-5d776d4f6b-lrs4g        1/1     Running   0          2m31s <br>
example-argocd-repo-server-d856ddbc5-xpjdg   1/1     Running   0          2m31s <br>
example-argocd-server-6d4c4b6c78-wnw62       1/1     Running   0          2m31s <br>

$ k edit svc example-argocd-server <br>
change type from clusterIP to NodePort <br>

$ minikube service example-argocd-server <br>
https://127.0.0.1:64853/ <br>
username: admin <br>
password is stored as secret called example-argocd-cluster <br>

![argocd](argocd.png)

#### step 13: login to ArgoCD and create new application
Provide repo url, path to deployment.yaml file <br>

![argocd-completed](argocd-complete.png)

spring-boot-app-fb7869bd9-8kkvv              1/1     Running   0          4m51s <br>
spring-boot-app-fb7869bd9-lkdfj              1/1     Running   0          4m51s <br>

----- *** -----

### Backup jenkins configuration to S3 bucket

![s3-backup](s3-backup.png)