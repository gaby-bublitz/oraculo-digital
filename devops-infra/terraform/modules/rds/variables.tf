variable "identifier" {
  type = string
}

variable "engine" {
  description = "postgres ou mysql — decidir conforme o desafio"
  type        = string
}

variable "engine_version" {
  type = string
}

variable "instance_class" {
  description = "Confirmar disponibilidade na conta AWS SENAC antes do apply"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "db_name" {
  type = string
}

variable "username" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets privadas para o DB subnet group"
  type        = list(string)
}

variable "vpc_security_group_ids" {
  type = list(string)
}

variable "secret_arn_for_password" {
  description = "ARN do Secrets Manager/Parameter Store com a senha — nunca hardcode senha em tfvars"
  type        = string
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
