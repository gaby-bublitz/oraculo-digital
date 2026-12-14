variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  description = "Versão do EKS — usar uma versão suportada pela AWS no momento do apply"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets (privadas, de preferência) onde o control plane e os nodes rodam"
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "ARN da IAM role do control plane EKS (ver módulo iam-oidc ou role dedicada)"
  type        = string
}

variable "node_role_arn" {
  description = "ARN da IAM role dos nodes do node group"
  type        = string
}

variable "node_instance_types" {
  description = "Tipos de instância permitidos pela conta AWS SENAC — confirmar antes do apply"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "tags" {
  type    = map(string)
  default = {}
}
