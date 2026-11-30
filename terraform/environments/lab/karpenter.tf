module "karpenter" {
  source = "../../modules/karpenter"

  cluster_name    = module.eks.cluster_name
  namespace       = "karpenter"
  service_account = "karpenter"
}

output "karpenter_controller_role_arn" {
  value = module.karpenter.controller_role_arn
}

output "karpenter_instance_profile_name" {
  value = module.karpenter.instance_profile_name
}

output "karpenter_interruption_queue_name" {
  value = module.karpenter.interruption_queue_name
}
