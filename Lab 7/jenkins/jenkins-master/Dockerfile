FROM jenkins/jenkins:lts

USER root

# Установка необходимых инструментов
RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/*

# Установка Docker CLI
RUN curl -fsSL https://get.docker.com | sh

# Возвращаемся к пользователю Jenkins
USER jenkins

# Установка плагинов
RUN jenkins-plugin-cli --plugins \
    git \
    workflow-aggregator \
    docker-workflow \
    blueocean
