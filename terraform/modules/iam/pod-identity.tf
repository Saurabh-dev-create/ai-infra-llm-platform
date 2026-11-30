locals {
  pod_identity_roles = {
    vpc_cni = {
      name       = "${var.name}-vpc-cni-role"
      policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
    }

    ebs_csi = {
      name       = "${var.name}-ebs-csi-role"
      policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
    }
  }
}

resource "aws_iam_role" "pod_identity" {
  for_each = local.pod_identity_roles

  name = each.value.name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "pod_identity" {
  for_each = local.pod_identity_roles

  role       = aws_iam_role.pod_identity[each.key].name
  policy_arn = each.value.policy_arn
}

output "vpc_cni_role_arn" {
  value = aws_iam_role.pod_identity["vpc_cni"].arn
}

output "ebs_csi_role_arn" {
  value = aws_iam_role.pod_identity["ebs_csi"].arn
}
