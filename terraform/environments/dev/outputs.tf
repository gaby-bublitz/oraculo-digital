output "instance_id" {
  value = aws_instance.dev.id
}

output "private_ip" {
  value = aws_instance.dev.private_ip
}

output "public_ip" {
  value = aws_instance.dev.public_ip
}

output "security_group_id" {
  value = aws_security_group.dev.id
}

output "subnet_id" {
  value = aws_subnet.dev.id
}
