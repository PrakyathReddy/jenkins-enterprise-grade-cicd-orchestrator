FROM maven:3.8-openjdk-17

# artifact path
ARG artifact=target/spring-boot-web.jar

WORKDIR /opt/app 

COPY ${artifact} app.jar 

ENTRYPOINT ["java","-jar","app.jar"]