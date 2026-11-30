resource "aws_iam_role" "controller" {
  name = "${var.cluster_name}-karpenter-controller-role"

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
      Condition = {
        StringEquals = {
          "aws:RequestTag/kubernetes-namespace"       = var.namespace
          "aws:RequestTag/kubernetes-service-account" = var.service_account
          "aws:RequestTag/eks-cluster-name"           = var.cluster_name
        }
      }
    }]
  })
}

locals {
  policy_names = toset([
    "NodeLifecyclePolicy",
    "IAMIntegrationPolicy",
    "EKSIntegrationPolicy",
    "InterruptionPolicy",
    "ZonalShiftPolicy",
    "ResourceDiscoveryPolicy"
  ])

  policy_variables = {
    partition     = data.aws_partition.current.partition
    region        = data.aws_region.current.region
    account_id    = data.aws_caller_identity.current.account_id
    cluster_name  = var.cluster_name
    node_role_arn = aws_iam_role.node.arn
    queue_arn     = aws_sqs_queue.interruption.arn
  }
}

resource "aws_iam_policy" "controller" {
  for_each = local.policy_names

  name = "${var.cluster_name}-karpenter-${each.value}"

  policy = each.value == "IAMIntegrationPolicy" ? jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowPassingInstanceRole"
      Effect   = "Allow"
      Action   = "iam:PassRole"
      Resource = aws_iam_role.node.arn
      Condition = {
        StringEquals = {
          "iam:PassedToService" = "ec2.amazonaws.com"
        }
      }
    }]
    }) : templatefile(
    "${path.module}/policies/${each.value}.json.tftpl",
    local.policy_variables
  )
}

resource "aws_iam_role_policy_attachment" "controller" {
  for_each = aws_iam_policy.controller

  role       = aws_iam_role.controller.name
  policy_arn = each.value.arn
}
