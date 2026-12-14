output "vpc_id" {
  value = module.vpc.vpc_id
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "ci_role_arn_hml" {
  value = module.iam_oidc_ci_hml.role_arn
}

output "ci_role_arn_prd" {
  value = module.iam_oidc_ci_prd.role_arn
}

output "alb_dns_name" {
  value = module.load_balancer.lb_dns_name
}
