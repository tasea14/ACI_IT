# **Отчёт по лабораторной работе: Ansible — деплой сайта и пользователя**

---

## **Цель работы**

1. Автоматизация развертывания **статического сайта** на сервере с помощью Nginx через Ansible.
2. Создание **технического пользователя `deploy`** с доступом по SSH-ключу и правами `sudo` через отдельный drop-in файл.

Цель — освоить базовые возможности Ansible: модули `package`, `file`, `unarchive`, `copy`, `authorized_key`, обработку handlers и проверку конфигурации через `command`.

---

## **Плейбук 1 — Статический сайт через Nginx**

### **Задачи**

1. Установка и запуск Nginx.
2. Создание каталога для сайта `/var/www/mysite`.
3. Распаковка архива `site.tar.gz` в каталог сайта.
4. Настройка виртуального хоста mysite.conf и активация через Nginx.
5. Проверка работы сайта по IP сервера.

---

### **Файловая структура проекта**

```
ACI_IT_labs/
├─ Lab 3/
│  ├─ playbooks/
│  │  ├─ 01_static_site.yml
│  │  └─ 02_deploy_user.yml
│  ├─ files/
│  │  ├─ site.tar.gz
│  │  ├─ mysite.conf
│  │  └─ deploy.pub
│  └─ inventory.ini

```

1. `01_static_site.yml` — развертывание сайта.
2. `02_deploy_user.yml` — создание пользователя deploy.
3. `files/site.tar.gz` — мини-сайт с index.html.
4. `files/mysite.conf` — конфигурация Nginx.
5. `files/deploy.pub` — публичный ключ для deploy.
6. `inventory.ini` — указание сервера и пользователя для Ansible.

---

### **Пример плейбука `01_static_site.yml`**

```yaml
---
---
- name: Установка и настройка статического сайта через Nginx
  hosts: all
  become: yes

  vars:
    web_root: /var/www/mysite

  tasks:

    - name: Установить Nginx
      apt:
        name: nginx
        state: present
        update_cache: yes

    - name: Запустить и включить nginx
      systemd:
        name: nginx
        state: started
        enabled: yes

    - name: Создать каталог для сайта
      file:
        path: "{{ web_root }}"
        state: directory
        owner: www-data
        group: www-data
        mode: '0755'

    - name: Скопировать архив сайта на сервер
      copy:
        src: files/site.tar.gz
        dest: /tmp/site.tar.gz
        owner: www-data
        group: www-data
        mode: '0644'

    - name: Распаковать архив сайта
      unarchive:
        src: /tmp/site.tar.gz
        dest: "{{ web_root }}"
        remote_src: yes
        owner: www-data
        group: www-data
      notify: Перезапустить nginx

    - name: Скопировать конфиг Nginx для сайта
      copy:
        src: files/mysite.conf
        dest: /etc/nginx/sites-available/mysite.conf
        owner: root
        group: root
        mode: '0644'
      notify: Перезапустить nginx

    - name: Активировать сайт
      file:
        src: /etc/nginx/sites-available/mysite.conf
        dest: /etc/nginx/sites-enabled/mysite.conf
        state: link
      notify: Перезапустить nginx

  handlers:
    - name: Перезапустить nginx
      systemd:
        name: nginx
        state: restarted

```

---

### **Проверка работы плейбука**

1. Подключение к серверу через SSH.
2. Выполнение:

```bash
ansible-playbook -i inventory.ini playbooks/01_static_site.yml
```

3. Проверка в браузере: открыв IP сервера, должен показываться мини-сайт.

![alt text](img/1.png)
---

## **Плейбук 2 — Пользователь деплоя и sudoers drop-in**

### **Задачи**

1. Создание пользователя `deploy` и добавление в группу `sudo`.
2. Добавление публичного ключа в `~deploy/.ssh/authorized_keys`.
3. Создание файла `/etc/sudoers.d/deploy` с правилом `deploy ALL=(ALL) NOPASSWD:ALL`.
4. Проверка синтаксиса через `visudo -cf`.

---

### **Пример плейбука `02_deploy_user.yml`**

```yaml
---
---
- name: Создание пользователя деплоя и настройка sudo
  hosts: all
  become: yes

  vars:
    deploy_user: deploy
    deploy_pub_key: "{{ playbook_dir }}/files/deploy_key.pub"

  tasks:

    - name: Создать пользователя deploy
      user:
        name: "{{ deploy_user }}"
        groups: sudo
        shell: /bin/bash
        state: present

    - name: Создать каталог .ssh для deploy
      file:
        path: "/home/{{ deploy_user }}/.ssh"
        state: directory
        owner: "{{ deploy_user }}"
        group: "{{ deploy_user }}"
        mode: '0700'

    - name: Добавить публичный ключ в authorized_keys
      authorized_key:
        user: "{{ deploy_user }}"
        state: present
        key: "{{ lookup('file', deploy_pub_key) }}"

    - name: Создать sudoers drop-in файл
      copy:
        dest: "/etc/sudoers.d/{{ deploy_user }}"
        content: "{{ deploy_user }} ALL=(ALL) NOPASSWD:ALL"
        owner: root
        group: root
        mode: '0440'

    - name: Проверить синтаксис sudoers
      command: visudo -cf "/etc/sudoers.d/{{ deploy_user }}"

```

---

### **Проверка работы**

1. Запуск плейбука:

```bash
ansible-playbook -i inventory.ini playbooks/02_deploy_user.yml
```

2. Проверка:

```bash
ssh -i ~/.ssh/deploy.pem deploy@IP_СЕРВЕРА
sudo whoami
```

* Должно показать `root` без запроса пароля.
![alt text](image-1.png)

3. Проверка sudoers:

```bash
sudo visudo -cf /etc/sudoers.d/deploy
```

* Синтаксис корректен → нет ошибок.
![alt text](img/2.png)
---

## **Выводы**

1. Использование Ansible позволяет **автоматизировать развертывание статического сайта** и настройку системного пользователя.
2. Модули `unarchive`, `copy`, `authorized_key`, `file` и `service` упрощают работу с файлами и сервисами.
3. Проверка синтаксиса sudoers через `visudo -cf` обеспечивает **безопасность изменения прав пользователей**.
4. Такой подход минимизирует ручные операции и ошибки, ускоряет развертывание.

