variable "name" {
  description = "Nome base dos security groups"
  type        = string
}

variable "vpc_id" {
  description = "VPC onde os security groups serão criados"
  type        = string
}

variable "ingress_cidr_blocks" {
  description = "CIDRs autorizados a acessar os serviços expostos (nunca 0.0.0.0/0 por padrão)"
  type        = list(string)
  default     = []
}

variable "ingress_ports" {
  description = "Portas liberadas para ingress_cidr_blocks"
  type        = list(number)
  default     = [443]
}

variable "tags" {
  type    = map(string)
  default = {}
}
