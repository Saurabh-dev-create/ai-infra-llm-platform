variable "gpu_desired_size" {
  type    = number
  default = 0

  validation {
    condition     = contains([0, 1, 2], var.gpu_desired_size)
    error_message = "GPU desired size must be 0, 1 or 2."
  }
}

module "addons" {
  source = "../../modules/addons"

  cluster_name     = module.eks.cluster_name
  vpc_cni_role_arn = module.iam.vpc_cni_role_arn
  ebs_csi_role_arn = module.iam.ebs_csi_role_arn

  depends_on = [
    module.eks,
    module.iam
  ]
}

module "node_groups" {
  source = "../../modules/node-groups"

  cluster_name       = module.eks.cluster_name
  cluster_version    = module.eks.cluster_version
  node_role_arn      = module.iam.node_role_arn
  private_subnet_ids = module.vpc.private_subnet_ids
  gpu_desired_size   = var.gpu_desired_size

  depends_on = [
    module.iam
  ]
}

resource "aws_eks_addon" "coredns" {
  cluster_name  = module.eks.cluster_name
  addon_name    = "coredns"
  addon_version = "v1.14.7-eksbuild.35"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [module.node_groups, module.addons]
}

resource "aws_eks_addon" "ebs_csi" {
  cluster_name  = module.eks.cluster_name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = "v1.68.1-eksbuild.1"

  pod_identity_association {
    role_arn        = module.iam.ebs_csi_role_arn
    service_account = "ebs-csi-controller-sa"
  }

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  depends_on = [module.node_groups, module.addons]
}

output "cpu_node_group_name" {
  value = module.node_groups.cpu_node_group_name
}

output "gpu_node_group_name" {
  value = module.node_groups.gpu_node_group_name
}

output "gpu_desired_size" {
  value = module.node_groups.gpu_desired_size
}
