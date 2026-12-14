terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  # Backend remoto (S3 + DynamoDB lock) a configurar quando o bucket/tabela
  # de state existirem na conta SENAC. Local state só serve para `validate`/`plan`.
  # backend "s3" {
  #   bucket         = "<definir>"
  #   key            = "hackathon-grupo02/core/terraform.tfstate"
  #   region         = "<definir>"
  #   dynamodb_table = "<definir>"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
