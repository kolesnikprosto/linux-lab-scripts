#!/bin/bash
set -Eeuo pipefail

PROJECT_DIR="/home/vboxuser/linux-lab-scripts"
BACKUP_DIR="/home/vboxuser/jenkins-backups"
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="$BACKUP_DIR/jenkins-$DATE.tar.gz"

mkdir -p "$BACKUP_DIR"
cd "$PROJECT_DIR"

restart_jenkins() {
    docker compose start jenkins-master
}

trap restart_jenkins EXIT

echo "Зупиняємо Jenkins Master..."
docker compose stop jenkins-master

echo "Створюємо резервну копію..."
tar -czf "$BACKUP_FILE" -C "$PROJECT_DIR" jenkins_home

echo "Видаляємо резервні копії, старші за 7 днів..."
find "$BACKUP_DIR" -type f -name "jenkins-*.tar.gz" -mtime +7 -delete

echo "Резервну копію створено: $BACKUP_FILE"
