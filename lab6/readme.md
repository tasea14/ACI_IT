

Ход выполнения работы
1. Создание конфигурации Terraform

Создана директория проекта:

C:\Users\user\ACI_IT_labs\aws_simple_lab


Внутри директории созданы файлы:

main.tf — описание провайдера и ресурсов

variables.tf — входные переменные

outputs.tf — вывод результатов

terraform.tfvars — значения переменных

Настроен провайдер AWS через переменную aws_region:

provider "aws" {
  region = var.aws_region
}

2. Настройка переменных

Файл variables.tf:

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

variable "env" {
  description = "Environment"
  type        = string
  default     = "dev"
}


Файл terraform.tfvars:

aws_region = "eu-central-1"
env        = "dev"

3. Развёртывание EC2-инстанса

В main.tf создан ресурс EC2:

resource "aws_instance" "web" {
  ami           = "ami-099981549d4358e9a"
  instance_type = "t3.micro"

  tags = {
    Name = "WebServer-${var.env}"
  }
}


Инстанс развернут с типом t3.micro

Добавлен тег Name с названием окружения

4. Создание S3-бакета для ресурсов

В main.tf создан ресурс S3:

resource "aws_s3_bucket" "bucket" {
  bucket = "my-simple-bucket-nataliia-${var.env}"
}

resource "aws_s3_bucket_public_access_block" "block" {
  bucket                  = aws_s3_bucket.bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


✅ Примечание:

ACL private больше не используется, так как AWS запрещает ACL для новых бакетов

Приватность обеспечена через Public Access Block, блокирующий публичный доступ

5. Настройка выходных данных

Файл outputs.tf:

output "instance_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.web.public_ip
}

output "bucket_name" {
  description = "Created S3 bucket name"
  value       = aws_s3_bucket.bucket.bucket
}

6. Настройка удалённого состояния

Создан вручную S3-бакет для хранения terraform.tfstate:

my-tf-state-simple-natysea


Включено: Versioning и Server-side encryption (SSE-S3)

Настроен backend в main.tf:

terraform {
  required_version = ">= 1.0"

  backend "s3" {
    bucket  = "my-tf-state-simple-natysea"
    key     = "terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}


State хранится в S3, локальный terraform.tfstate не создаётся.

7. Выполнение и проверка

Команды и результаты:

terraform init -reconfigure
terraform plan
terraform apply
terraform output


Пример вывода terraform output:

instance_public_ip = "3.123.45.67"
bucket_name        = "my-simple-bucket-nataliia-dev"


Проверено в AWS Console:

EC2 instance создан ✅

S3-бакет создан ✅

Backend state сохраняется в S3 ✅

8. Очистка ресурсов
terraform destroy


EC2-инстанс удалён

S3-бакет удалён

Проверено в AWS Console ✅

9. Вывод

Лабораторная работа выполнена полностью.

Создан EC2-инстанс и S3-бакет через Terraform.

Настроено безопасное хранение состояния в S3.

Приватность бакета обеспечена через Public Access Block.

Проверены все выходные данные Terraform.

Ресурсы успешно удалены после выполнения.








# **Отчёт по лабораторной работе: Простое развертывание EC2 и S3 на AWS с Terraform**

---

## **Цель работы**

Научиться создавать базовую инфраструктуру на AWS с помощью Terraform, включая:

1. Виртуальную машину EC2,
2. S3-бакет для хранения данных,
3. Безопасное хранение состояния Terraform в S3.

---

## **Ход выполнения работы**

1. Создание конфигурации Terraform

1.1 Создана директория проекта:

```
C:\Users\user\ACI_IT_labs\aws_simple_lab

```

1.2 Внутри директории созданы файлы:

- `main.tf` — описание провайдера и ресурсов
- `variables.tf` — входные переменные
- `outputs.tf` — вывод результатов
- `terraform.tfvars` — значения переменных

1.3 Настроен провайдер AWS через переменную `aws_region`:

```
provider "aws" {
  region = var.aws_region
}

```


2. Настройка переменных 

2.1 Файл `variables.tf` 

```
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

variable "env" {
  description = "Environment"
  type        = string
  default     = "dev"
}

```

2.2 Файл `terrafoerm.tfvars` 

```
aws_region = "eu-central-1"
env        = "dev"

```

3. Развёртывание EC2-инстанса

В `main.tf` создан ресурс EC2:

```
resource "aws_instance" "web" {
  ami           = "ami-099981549d4358e9a"
  instance_type = "t3.micro"

  tags = {
    Name = "WebServer-${var.env}"
  }
}

```
- Инстанс развернут с типом t3.micro
- Добавлен тег Name с названием окружения


4. Создание S3-бакета для ресурсов
В `main.tf` создан ресурс S3:

```
resource "aws_s3_bucket" "bucket" {
  bucket = "my-simple-bucket-nataliia-${var.env}"
}

resource "aws_s3_bucket_public_access_block" "block" {
  bucket                  = aws_s3_bucket.bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

```

- ACL private больше не используется, так как AWS запрещает ACL для новых бакетов
- Приватность обеспечена через Public Access Block, блокирующий публичный доступ


5. Настройка выходных данных
Файл `outputs.tf` 

```
output "instance_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.web.public_ip
}

output "bucket_name" {
  description = "Created S3 bucket name"
  value       = aws_s3_bucket.bucket.bucket
}

```

6. Настройка удалённого состояния

Создан вручную S3-бакет для хранения `terraform.tfstate`

```
my-tf-state-simple-natysea

```

- Включено: Versioning и Server-side encryption (SSE-S3)
- Настроен backend в main.tf:

```
terraform {
  required_version = ">= 1.0"

  backend "s3" {
    bucket  = "my-tf-state-simple-natysea"
    key     = "terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}

```

- State хранится в S3, локальный `terraform.tfstate` не создаётся.


7. Выполнение и проверка

```
terraform init -reconfigure
terraform plan
terraform apply
terraform output

```
Пример вывода  `terraform output`:

```
instance_public_ip = "3.123.45.67"
bucket_name        = "my-simple-bucket-nataliia-dev"

```

Проверено в AWS Console:

1. EC2 instance создан 
2. S3-бакет создан 
3. Backend state сохраняется в S3 


8. Очистка ресурсов

```
terraform destroy

```

- EC2-инстанс удалён
- S3-бакет удалён
- Проверено в AWS Console 

Фото для отчета :

![alt text](img/1.png)
![Alt text](img/2.png)
![Alt text](img/3.png)

## Вывод

1. Лабораторная работа выполнена полностью.
2. Создан EC2-инстанс и S3-бакет через Terraform.
3. Настроено безопасное хранение состояния в S3.
4. Приватность бакета обеспечена через Public Access Block.
5. Проверены все выходные данные Terraform.