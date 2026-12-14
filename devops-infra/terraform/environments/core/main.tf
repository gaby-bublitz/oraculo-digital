# Ambiente único: a conta AWS SENAC é compartilhada e tem orçamento/capacidade
# limitados, então HML e PRD usam o MESMO cluster EKS, separados por
# namespace Kubernetes (ver ../../../kubernetes/overlays/hml e /prd),
# em vez de dois clusters/VPCs duplicados.
locals {
  name = var.project_name
  tags = merge(var.tags, { Project = var.project_name })
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = local.name
  cidr_block           = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = true
  tags                 = local.tags
}

module "security_groups" {
  source = "../../modules/security-groups"

  name                = local.name
  vpc_id              = module.vpc.vpc_id
  ingress_cidr_blocks = [] # preencher explicitamente quando houver domínio/CDN definidos
  ingress_ports       = [443]
  tags                = local.tags
}

module "ecr" {
  source = "../../modules/ecr"

  repository_names = var.ecr_repository_names
  tags             = local.tags
}

# IAM roles mínimas exigidas pelo EKS (control plane e node group).
data "aws_iam_policy_document" "eks_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  name               = "${local.name}-eks-cluster"
  assume_role_policy = data.aws_iam_policy_document.eks_assume.json
  tags               = local.tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

data "aws_iam_policy_document" "eks_node_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_node" {
  name               = "${local.name}-eks-node"
  assume_role_policy = data.aws_iam_policy_document.eks_node_assume.json
  tags               = local.tags
}

resource "aws_iam_role_policy_attachment" "eks_node_worker" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_node_cni" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_node_ecr" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

module "eks" {
  source = "../../modules/eks"

  cluster_name        = local.name
  kubernetes_version  = var.eks_kubernetes_version
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  cluster_role_arn    = aws_iam_role.eks_cluster.arn
  node_role_arn       = aws_iam_role.eks_node.arn
  node_instance_types = var.eks_node_instance_types
  tags                = local.tags
}

# Duas roles de CI distintas via OIDC GitLab<->AWS, uma por branch protegida,
# para que HML e PRD tenham permissões diferentes mesmo compartilhando cluster.
module "iam_oidc_ci_hml" {
  source = "../../modules/iam-oidc"

  gitlab_project_path = var.gitlab_project_path
  allowed_ref_pattern = "hml"
  role_name           = "${local.name}-ci-hml"
  tags                = local.tags

  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser",
  ]
}

module "iam_oidc_ci_prd" {
  source = "../../modules/iam-oidc"

  gitlab_project_path = var.gitlab_project_path
  allowed_ref_pattern = "main"
  role_name           = "${local.name}-ci-prd"
  tags                = local.tags

  # PRD promove os mesmos digests aprovados em HML — a policy aqui cobre
  # apenas pull/deploy, não build, reforçando que PRD não reconstrói imagem.
  policy_arns = [
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
  ]
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  name               = "${local.name}-alb"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.security_groups.app_security_group_id]
  tags               = local.tags
}

# Módulos opcionais (rds, s3) não são instanciados aqui — só adicionar
# quando o desafio confirmar a necessidade (ver docs/checklist-decisoes-desafio.md).
# Os namespaces hml/prd dentro do cluster são criados via Kubernetes
# (ver ../../../kubernetes/base e /overlays), não por este Terraform.
