variable "aws_region" {
  type = string
}

variable "project_name" {
  type    = string
  default = "hackathon-grupo02"
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "eks_kubernetes_version" {
  type = string
}

variable "eks_node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "ecr_repository_names" {
  type = list(string)
}

variable "gitlab_project_path" {
  description = "Caminho do projeto/grupo GitLab autorizado via OIDC"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
