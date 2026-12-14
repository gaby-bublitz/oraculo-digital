variable "name" {
  description = "Nome base da VPC (ex.: hackathon-grupo02-hml)"
  type        = string
}

variable "cidr_block" {
  description = "CIDR da VPC"
  type        = string
}

variable "azs" {
  description = "Availability Zones a usar"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDRs das subnets públicas, uma por AZ"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDRs das subnets privadas, uma por AZ"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Se false, subnets privadas não têm saída à internet (reduz custo)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags comuns aplicadas a todos os recursos"
  type        = map(string)
  default     = {}
}
