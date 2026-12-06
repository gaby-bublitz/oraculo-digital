# Credenciais temporárias via OIDC GitLab<->AWS: sem access keys de longa duração
# armazenadas no GitLab. A pipeline assume esta role com um id_token do job.
data "tls_certificate" "gitlab" {
  url = var.gitlab_oidc_url
}

resource "aws_iam_openid_connect_provider" "gitlab" {
  url             = var.gitlab_oidc_url
  client_id_list  = [var.gitlab_oidc_client_id]
  thumbprint_list = [data.tls_certificate.gitlab.certificates[0].sha1_fingerprint]

  tags = var.tags
}

data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.gitlab.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.gitlab_oidc_url, "https://", "")}:aud"
      values   = [var.gitlab_oidc_client_id]
    }

    condition {
      test     = "StringLike"
      variable = "${replace(var.gitlab_oidc_url, "https://", "")}:sub"
      values   = ["project_path:${var.gitlab_project_path}:ref_type:branch:ref:${var.allowed_ref_pattern}"]
    }
  }
}

resource "aws_iam_role" "ci" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "ci" {
  for_each   = toset(var.policy_arns)
  role       = aws_iam_role.ci.name
  policy_arn = each.value
}
