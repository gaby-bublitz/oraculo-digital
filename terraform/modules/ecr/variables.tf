variable "repository_names" {
  description = "Nomes dos repositórios ECR a criar (um por aplicação)"
  type        = list(string)
}

variable "scan_on_push" {
  description = "Scan automático de vulnerabilidades (Trivy/ECR scan) a cada push de imagem"
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
