# **Отчёт по лабораторной работе: Расширенный пайплайн в GitLab CI для Laravel**

---

## **Цель работы**

Получить практический опыт настройки собственного CI/CD-сервера с GitLab Community Edition и реализации конвейера для Laravel-приложения, включая тестирование, сборку Docker-образа и деплой.

---

## **Задание 1 — Развёртывание GitLab CE**

### **Задачи**

1. Поднять виртуальную машину с Ubuntu 22.04 Server.
2. Установить GitLab CE через Docker.
3. Настроить внешний URL и SSH-порт.
4. Получить пароль для root.

---

### **Команда установки GitLab CE**

```bash
docker run -d \
  --hostname 192.168.100.75 \
  -p 80:80 \
  -p 443:443 \
  -p 8022:22 \
  --name gitlab \
  -e GITLAB_OMNIBUS_CONFIG="external_url='http://192.168.100.75'; gitlab_rails['gitlab_shell_ssh_port']=8022" \
  -v gitlab-data:/var/opt/gitlab \
  -v ~/gitlab-config:/etc/gitlab \
  gitlab/gitlab-ce:latest
```

---

### **Проверка готовности**

```bash
docker logs -f gitlab
```

Ожидайте строку "GitLab is ready".

---

### **Получение пароля root**

```bash
docker exec -it gitlab cat /etc/gitlab/initial_root_password
```

---

## **Задание 2 — Настройка Runner**

### **Задачи**

1. Установить GitLab Runner.
2. Зарегистрировать Runner в GitLab.
3. Настроить Executor на Docker.

---

### **Установка GitLab Runner**

```bash
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | sudo bash
sudo apt-get install -y gitlab-runner
```

---

### **Регистрация Runner**

```bash
gitlab-runner register \
  --url "http://<vm_ip>:8080" \
  --token "<your_authentication_token>" \
  --executor "docker" \
  --docker-image "php:8.2-cli" \
  --description "laravel-runner"

gitlab-runner run
```

---

### **Проверка статуса**

```bash
sudo gitlab-runner status
```

---

## **Задание 3 — Создание проекта и репозитория**

### **Задачи**

1. Создать новый проект в GitLab.
2. Клонировать репозиторий локально.
3. Настроить Laravel-проект.
4. Добавить Dockerfile.
5. Создать .gitlab-ci.yml.

---

### **Клонирование репозитория**

```bash
git clone http://192.168.100.75:8080/root/laravel-app.git ~/laravel-app
cd ~/laravel-app
```

---

### **Копирование Laravel-проекта**

```bash
cp laravel/* laravel-app/ -r
```

---

### **Dockerfile**

```dockerfile
FROM php:8.2-apache

RUN apt-get update && apt-get install -y \
    libpng-dev libonig-dev libxml2-dev \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY . /var/www/html
RUN composer install --no-scripts --no-interaction
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
RUN chmod -R 775 /var/www/html/storage

RUN a2enmod rewrite
EXPOSE 80

CMD ["apache2-foreground"]
```

---

### **.gitlab-ci.yml**

```yaml
stages:
  - test
  - build

services:
  - mysql:8.0

variables:
  MYSQL_DATABASE: laravel_test
  MYSQL_ROOT_PASSWORD: root
  DB_HOST: mysql

test:
  stage: test
  image: php:8.2-cli
  before_script:
    - apt-get update -yqq
    - apt-get install -yqq libpng-dev libonig-dev libxml2-dev libzip-dev unzip git
    - docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath
    - curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
    - composer install --no-scripts --no-interaction
    - cp .env.testing .env
    - php artisan key:generate
    - php artisan migrate --seed
    - cp .env .env.testing
    - php artisan config:clear
  script:
    - vendor/bin/phpunit
  after_script:
    - rm -f .env

build:
  stage: build
  image: docker:24.0.5
  services:
    - docker:24.0.5-dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $CI_REGISTRY_IMAGE:latest .
    - docker push $CI_REGISTRY_IMAGE:latest
```

---

### **Коммит и пуш**

```bash
git add .
git commit -m "Add Laravel app with CI/CD config"
git push -u origin main
```

---

## **Задание 4 — Запуск и проверка конвейера**

### **Проверка пайплайна**

1. Перейдите в **CI/CD > Pipelines** в проекте.
2. Пайплайн запустится автоматически.
3. Проверьте логи каждого job.

---

### **Возможные проблемы**

- Статус `pending` долго висит:
  - Проверьте статус Runner: `sudo gitlab-runner status`
  - Проверьте теги в `.gitlab-ci.yml` и настройках Runner'а

---

## **Задание 5 — Итог проверки**

1. GitLab с проектом Laravel работает.
2. Пайпайн выполняет тесты PHPUnit.
3. Docker-образ собран и доступен в **Packages & Registries > Container Registry**.
4. История пайплайнов в **CI/CD > Pipelines**.

---

## **Выводы**

1. GitLab CI/CD позволяет автоматизировать тестирование и сборку приложений.
2. Настройка Runner обеспечивает выполнение jobs в изолированных окружениях.
3. Пайплайн для Laravel включает стадии тестирования и сборки Docker-образа.
4. Использование Docker в CI/CD обеспечивает воспроизводимость окружения.
