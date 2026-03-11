terraform {
  required_version = ">= 1.0"

  backend "s3" {
    bucket  = "my-tf-state-simple-natysea"
    key     = "terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}

provider "aws" {
  region = var.aws_region
}

# EC2 instance
resource "aws_instance" "web" {
  ami           = "ami-099981549d4358e9a"
  instance_type = "t3.micro"

  tags = {
    Name = "WebServer-${var.env}"
  }
}

# S3 bucket
resource "aws_s3_bucket" "bucket" {
  bucket = "my-simple-bucket-nataliia-${var.env}"
  acl    = "private"
}



