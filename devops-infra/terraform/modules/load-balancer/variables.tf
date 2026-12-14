variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets públicas onde o ALB é criado"
  type        = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "certificate_arn" {
  description = "ARN do certificado ACM para HTTPS — deixar vazio para ambientes sem domínio ainda"
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
