# Recurso opcional — só usar se o desafio exigir persistência relacional.
# Senha nunca em texto puro: lida do Secrets Manager/Parameter Store via
# data source no ambiente que consome este módulo.
data "aws_secretsmanager_secret_version" "password" {
  secret_id = var.secret_arn_for_password
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnet-group"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_db_instance" "this" {
  identifier             = var.identifier
  engine                 = var.engine
  engine_version         = var.engine_version
  instance_class         = var.instance_class
  allocated_storage      = var.allocated_storage
  db_name                = var.db_name
  username               = var.username
  password               = data.aws_secretsmanager_secret_version.password.secret_string
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.vpc_security_group_ids
  multi_az               = var.multi_az
  storage_encrypted      = true
  skip_final_snapshot    = true # ajustar para false quando o ambiente for realmente PRD

  tags = merge(var.tags, { Name = var.identifier })
}
