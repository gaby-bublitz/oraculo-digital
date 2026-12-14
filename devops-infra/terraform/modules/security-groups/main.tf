# Security group único e genérico para os serviços da aplicação.
# Sem CIDRs públicos por padrão: ingress_cidr_blocks deve ser preenchido
# explicitamente pelo ambiente (nunca "0.0.0.0/0" para resolver conectividade).
resource "aws_security_group" "app" {
  name        = "${var.name}-app-sg"
  description = "Security group das aplicações do Grupo 02"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = length(var.ingress_cidr_blocks) > 0 ? var.ingress_ports : []
    content {
      description = "Ingress autorizado na porta ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = var.ingress_cidr_blocks
    }
  }

  egress {
    description = "Egress liberado"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-app-sg" })
}
