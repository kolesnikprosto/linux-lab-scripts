# Lab 7 — Jenkins Docker Environment

Docker-середовище для Jenkins, створене за допомогою Docker Compose.

## Реалізовано

- Jenkins Master на базі офіційного образу Jenkins LTS.
- Jenkins Agents із різними наборами інструментів:
  - Docker Agent — build-essential та rpm.
  - Python Agent — Python 3 та pip.
  - Node.js Agent — Node.js та npm.
  - Java Agent — окремий Dockerfile.
- Спільна Docker-мережа для взаємодії контейнерів.
- Збереження даних Jenkins на хості через bind mount.
- Автоматичне резервне копіювання за допомогою Bash та Cron.
- HTTPS-доступ до Jenkins через Nginx Reverse Proxy.
- Самопідписаний SSL-сертифікат.

## Структура проєкту

```text
Lab 7/
├── docker-compose.yml
├── backup-jenkins.sh
├── jenkins/
│   ├── jenkins-master/
│   │   └── Dockerfile
│   ├── jenkins-agent/
│   │   └── Dockerfile
│   ├── python-agent/
│   │   └── Dockerfile
│   ├── node-agent/
│   │   └── Dockerfile
│   └── java-agent/
│       └── Dockerfile
└── nginx/
    └── nginx.conf
```

## Запуск

Перейдіть до каталогу лабораторної роботи:

```bash
cd "Lab 7"
```

Збірка Docker-образів:

```bash
docker compose build
```

Запуск контейнерів:

```bash
docker compose up -d
```

Перевірка стану контейнерів:

```bash
docker compose ps
```

Перегляд логів Jenkins Master:

```bash
docker compose logs -f jenkins-master
```

## Доступ до Jenkins

| Протокол | Адреса |
|---|---|
| HTTP | http://localhost:8080 |
| HTTPS | https://localhost:8443 |

HTTPS-з'єднання налаштовано через Nginx. Використовується самопідписаний SSL-сертифікат, тому браузер може показувати попередження про недовірений сертифікат.

## Jenkins Agents

У середовищі налаштовано чотири агенти з різними наборами інструментів.

| Agent | Інструменти |
|---|---|
| agent-1 | build-essential, rpm |
| python-agent | Python 3, pip |
| node-agent | Node.js, npm |
| java-agent | Окремий Dockerfile |

Агенти підключаються до Jenkins Master через WebSocket. Для призначення завдань використовуються labels.

## Збереження даних

Дані Jenkins зберігаються на хостовій системі в каталозі `jenkins_home`.

Для цього використовується bind mount:

```yaml
- ./jenkins_home:/var/jenkins_home
```

Це дозволяє зберігати конфігурацію Jenkins, користувачів, плагіни та завдання після перезапуску контейнера.

## Резервне копіювання

Для створення резервних копій використовується скрипт `backup-jenkins.sh`.

Ручний запуск:

```bash
./backup-jenkins.sh
```

Скрипт:
- зупиняє Jenkins Master;
- створює архів каталогу jenkins_home у форматі tar.gz;
- видаляє резервні копії, старші за 7 днів;
- повторно запускає Jenkins Master.

Автоматичне резервне копіювання налаштовано через Cron щодня о 02:00.

Резервні копії зберігаються окремо від репозиторію.

## HTTPS та Nginx

Nginx використовується як Reverse Proxy між клієнтом та Jenkins Master.

Налаштовано:
- HTTPS на порту 8443 хостової системи;
- TLS 1.2 та TLS 1.3;
- SSL-сертифікат;
- передачу запитів до Jenkins Master;
- підтримку WebSocket.

## Перевірка роботи

Під час тестування перевірено:

- запуск усіх Docker-контейнерів;
- підключення Jenkins Agents зі статусом Online;
- виконання тестового завдання `agent-test-build`;
- збереження даних Jenkins на хості;
- створення резервної копії;
- доступність Jenkins через HTTPS.

Тестове завдання на основному агенті завершилося успішно:

```text
Building remotely on agent-1 (docker-agent)
Finished: SUCCESS
```

HTTPS перевірено командою:

```bash
curl -k -I https://localhost:8443
```

Отримано відповідь HTTP 200 OK.
