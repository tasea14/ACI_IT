# **Отчёт по лабораторной работе: Автоматизация развертывания многоконтейнерного приложения с Docker Compose с использованием Ansible**

---

## **Цель работы**

Закрепить знания по Docker и Docker Compose путем автоматизации их установки и развертывания на удаленных виртуальных машинах с помощью Ansible. Студенты научатся объединять инструменты конфигурационного управления (Ansible) с контейнеризацией (Docker), создавая reproducible инфраструктуру.

---

## **Задание 1 — Установка Docker**

### **Задачи**

1. Установить необходимые пакеты (apt).
2. Добавить репозиторий Docker.
3. Установить docker-ce, docker-ce-cli, containerd.io.
4. Добавить пользователя в группу docker.
5. Установить Docker Compose как плагин.
6. Запустить и включить Docker.

---

### **Пример плейбука `install_docker.yml`**

```yaml
---
- name: Install Docker and Docker Compose on all hosts
  hosts: docker_hosts
  become: yes

  tasks:

    - name: Update apt cache
      apt:
        update_cache: yes

    - name: Install required packages
      apt:
        name:
          - apt-transport-https
          - ca-certificates
          - curl
          - software-properties-common
          - gnupg
        state: present

    - name: Add Docker GPG key
      shell: |
        install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
      args:
        creates: /etc/apt/keyrings/docker.gpg

    - name: Add Docker repository
      shell: |
        echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
        https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
        > /etc/apt/sources.list.d/docker.list
      args:
        creates: /etc/apt/sources.list.d/docker.list

    - name: Update apt cache again
      apt:
        update_cache: yes

    - name: Install Docker packages
      apt:
        name:
          - docker-ce
          - docker-ce-cli
          - containerd.io
          - docker-compose-plugin
        state: present

    - name: Add user to docker group
      user:
        name: "{{ ansible_user }}"
        groups: docker
        append: yes

    - name: Enable and start Docker
      systemd:
        name: docker
        enabled: yes
        state: started
```

---

### **Проверка работы плейбука**

1. Запуск плейбука:

```bash
ansible-playbook install_docker.yml
```

2. Проверка установки на сервере:

```bash
docker --version
docker compose version
```

---

## **Задание 2 — Создание Docker Compose файла**

### **Задачи**

1. Создать файл docker-compose.yml для стека WordPress + MySQL.
2. Настроить сервисы, volumes, networks, environment variables.

---

### **Пример файла `docker-compose.yml`**

```yaml
version: '3.8'

services:
  db:
    image: mysql:8.0
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: rootpassword
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wp_user
      MYSQL_PASSWORD: wp_password
    volumes:
      - db_data:/var/lib/mysql
    networks:
      - wp_network

  wordpress:
    image: wordpress:latest
    restart: always
    depends_on:
      - db
    environment:
      WORDPRESS_DB_HOST: db
      WORDPRESS_DB_NAME: wordpress
      WORDPRESS_DB_USER: wp_user
      WORDPRESS_DB_PASSWORD: wp_password
    ports:
      - "80:100"
    volumes:
      - wp_data:/var/www/html
    networks:
      - wp_network

volumes:
  db_data:
  wp_data:

networks:
  wp_network:
```

---

### **Описание компонентов**

- **db** — контейнер с MySQL 8.0
  - Том `db_data` для персистентности данных
  - Переменные окружения для настройки базы данных

- **wordpress** — контейнер с WordPress
  - Зависимость от db
  - Проброс порта 80
  - Том `wp_data` для сохранения файлов сайта

- **volumes** — именованные тома для данных
- **networks** — изолированная сеть для взаимодействия контейнеров

---

## **Задание 3 — Автоматизация развертывания Docker Compose**

### **Задачи**

1. Скопировать docker-compose.yml на удалённый сервер.
2. Запустить `docker compose up -d`.
3. Проверить статус контейнеров.

---

### **Пример плейбука `deploy_compose.yml`**

```yaml
---
- name: Deploy Docker Compose application
  hosts: docker_hosts
  become: yes

  tasks:
    - name: Create app directory
      file:
        path: /opt/wordpress
        state: directory
        owner: "{{ ansible_user }}"
        group: "{{ ansible_user }}"
        mode: '0755'

    - name: Copy docker-compose.yml to remote
      copy:
        src: docker-compose.yml
        dest: /opt/wordpress/docker-compose.yml
        owner: "{{ ansible_user }}"
        group: "{{ ansible_user }}"
        mode: '0644'

    - name: Start containers with docker compose
      command: docker compose -f /opt/wordpress/docker-compose.yml up -d
      args:
        chdir: /opt/wordpress
      register: compose_up

    - name: Show compose output
      debug:
        var: compose_up.stdout

    - name: Check running containers
      command: docker ps
      register: docker_ps

    - name: Display running containers
      debug:
        var: docker_ps.stdout
```

---

### **Проверка работы плейбука**

1. Запуск плейбука:

```bash
ansible-playbook deploy_compose.yml
```

2. Проверка статуса контейнеров:

```bash
docker ps
```

3. Доступ к WordPress:

```
http://IP_СЕРВЕРА
```

---

## **Выводы**

1. Ansible позволяет автоматизировать установку Docker и Docker Compose на удалённых серверах.
2. Docker Compose упрощает развёртывание многоконтейнерных приложений.
3. Объединение Ansible и Docker обеспечивает воспроизводимость инфраструктуры.
4. Плейбуки позволяют быстро разворачивать идентичные окружения на нескольких хостах.
