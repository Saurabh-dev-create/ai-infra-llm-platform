resource "aws_eks_access_entry" "node" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.node.arn
  type          = "EC2_LINUX"

  depends_on = [
    aws_iam_role_policy_attachment.node
  ]
}
