FROM jenkins/inbound-agent:latest

USER root

RUN apt-get update && apt-get install -y \
    build-essential \
    rpm \
    docker.io \
    && rm -rf /var/lib/apt/lists/*

RUN groupmod -g 971 docker && usermod -aG docker jenkins

USER jenkins
