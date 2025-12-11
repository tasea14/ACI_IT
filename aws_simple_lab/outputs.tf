output "instance_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.web.public_ip
}

output "bucket_name" {
  description = "Created S3 bucket name"
  value       = aws_s3_bucket.bucket.bucket
}
