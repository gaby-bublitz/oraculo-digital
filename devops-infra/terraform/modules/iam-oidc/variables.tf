variable "gitlab_oidc_url" {
  description = "URL do provedor OIDC do GitLab (ex.: https://gitlab.com)"
  type        = string
  default     = "https://gitlab.com"
}

variable "gitlab_oidc_client_id" {
  description = "Audience configurada no id_tokens do .gitlab-ci.yml (ex.: https://gitlab.com)"
  type        = string
  default     = "https://gitlab.com"
}

variable "gitlab_project_path" {
  description = "Caminho completo do projeto/grupo GitLab autorizado a assumir a role (ex.: grupo02/devops-infra)"
  type        = string
}

variable "allowed_ref_pattern" {
  description = "Padrão de ref autorizado a assumir a role via OIDC (ex.: refs/heads/hml ou refs/heads/main)"
  type        = string
}

variable "role_name" {
  type = string
}

variable "policy_arns" {
  description = "ARNs de policies gerenciadas a anexar à role — manter mínimo privilégio, nunca AdministratorAccess"
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
