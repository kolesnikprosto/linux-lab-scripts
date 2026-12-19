# Лабораторна робота №5. Створення DEB-пакета

## Мета роботи

Ознайомитися зі створенням DEB-пакетів в Ubuntu Linux, навчитися налаштовувати їх збирання, встановлення та видалення, а також розміщувати пакети у власному репозиторії Launchpad PPA.

## Опис проєкту

У цій лабораторній роботі було створено DEB-пакет для Bash-утиліти `count-files`.

Програма призначена для підрахунку звичайних файлів у каталогах. Вона підтримує фільтрацію за розширенням, рекурсивний пошук у підкаталогах та використання конфігураційного файлу.

## Структура проєкту

```text
lab5/
├── config/
│   └── count-files.conf
├── debian/
│   ├── changelog
│   ├── control
│   ├── copyright
│   ├── install
│   ├── postinst
│   ├── prerm
│   ├── rules
│   └── source/
│       └── format
├── packages/
│   └── count-files_1.0.1_all.deb
├── count_files.sh
└── README.md
```

## Виконання роботи

### 1. Підготовка середовища

Для створення пакета було встановлено необхідні інструменти:

```bash
sudo apt update
sudo apt install build-essential debhelper devscripts dh-make git
```

### 2. Підготовка файлів пакета

Було створено структуру проєкту та каталог `debian` за допомогою `dh_make`.

У файлі `debian/control` вказано назву пакета, версію, архітектуру, залежності та опис програми.

Для збирання було налаштовано файл `debian/rules`, який визначає розміщення виконуваного файлу та конфігурації:

- `/usr/bin/count_files`
- `/etc/count-files.conf`

### 3. Конфігураційний файл

Було створено конфігураційний файл `config/count-files.conf`:

```bash
TARGET_DIR="/etc"
EXTENSION="conf"
RECURSIVE=true
```

Під час встановлення він розміщується в `/etc/count-files.conf`.

### 4. Сценарії встановлення та видалення

Для виконання додаткових дій під час роботи з пакетом створено два сценарії:

- `postinst` — виводить повідомлення після успішного встановлення пакета.
- `prerm` — виводить повідомлення перед видаленням пакета.

### 5. Збирання DEB-пакета

Для створення пакета було використано команду:

```bash
dpkg-buildpackage -us -uc -b
```

У результаті отримано файл:

`count-files_1.0.1_all.deb`

Перевірити вміст пакета можна командою:

```bash
dpkg -c ../count-files_1.0.1_all.deb
```

### 6. Встановлення та перевірка

Пакет було встановлено за допомогою APT:

```bash
sudo apt install ./packages/count-files_1.0.1_all.deb
```

Після встановлення перевірено наявність програми та її роботу:

```bash
dpkg -l count-files
which count_files
count_files -h
```

### 7. Публікація пакета в Launchpad PPA

Для розповсюдження пакета було створено власний репозиторій Launchpad PPA.

**Репозиторій:** [vladosiklosik/ppa](https://launchpad.net/~vladosiklosik/+archive/ubuntu/ppa)

Для підготовки пакета до публікації було створено GPG-ключ, додано його до Launchpad та підписано вихідний пакет.

Збирання пакета на сервері Launchpad завершилося успішно для архітектури `amd64`.

Додавання PPA в Ubuntu:

```bash
sudo add-apt-repository ppa:vladosiklosik/ppa
sudo apt update
sudo apt install count-files
```

## Порівняння DEB та RPM

| Критерій | DEB | RPM |
|---|---|---|
| Дистрибутиви | Debian, Ubuntu | Fedora, RHEL |
| Формат файлу | `.deb` | `.rpm` |
| Менеджер пакетів | APT, dpkg | DNF, RPM |
| Файл налаштування | `debian/control` | SPEC-файл |
| Залежності | Depends | Requires |
| Сценарії | postinst, prerm | %post, %preun |
| Інструмент збирання | dpkg-buildpackage | rpmbuild |

Основна відмінність полягає в екосистемах та інструментах, які використовуються для створення і керування пакетами. Обидва формати дозволяють встановлювати програми, керувати залежностями та видаляти програмне забезпечення.

## Скріншоти виконання роботи

<img width="1280" height="653" alt="image_fccf04e2fde16dfc" src="https://github.com/user-attachments/assets/69c9eef3-161a-42b2-93ac-e42c3e5c3bf7" />

<img width="1280" height="738" alt="image_28d66f8732ae175b" src="https://github.com/user-attachments/assets/5e703803-97d0-48a1-b1ea-72550aedf3e7" />

<img width="1280" height="576" alt="image_fa6f7d40b9436163" src="https://github.com/user-attachments/assets/0871a2c8-a2fe-49f1-b34c-454f22d40f03" />

<img width="642" height="543" alt="image_92226bd2b1ba03f2" src="https://github.com/user-attachments/assets/df0fb44e-dfcf-4be5-8283-2a790d7c2144" />


## Висновок

Під час виконання лабораторної роботи було створено DEB-пакет для Bash-утиліти `count-files`. Налаштовано конфігураційний файл, сценарії встановлення та видалення, виконано локальне збирання й перевірку пакета. Також було створено власний Launchpad PPA та опубліковано в ньому пакет. У результаті отримано практичні навички роботи з DEB-пакетами та системою керування пакетами APT.
