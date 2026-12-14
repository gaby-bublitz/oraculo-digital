variable "enable_public_web" {
  description = "Habilita a publicacao Web autorizada do Oraculo"
  type        = bool
  default     = true
}

variable "app_domain" {
  description = "Dominio autorizado para o Oraculo Digital"
  type        = string
  default     = "oraculo.devopsenac.com"
}

data "aws_route53_zone" "senac" {
  name         = "devopsenac.com."
  private_zone = false
}

resource "aws_route53_record" "oraculo" {
  count = var.enable_public_web ? 1 : 0

  zone_id = data.aws_route53_zone.senac.zone_id
  name    = var.app_domain
  type    = "A"
  ttl     = 300

  records = [aws_instance.dev.public_ip]

  allow_overwrite = false
}

output "application_url" {
  description = "URL planejada da aplicacao"
  value       = var.enable_public_web ? "https://${var.app_domain}" : null
}
