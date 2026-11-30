output "network_addons" {
  value = {
    vpc_cni            = aws_eks_addon.vpc_cni.addon_version
    kube_proxy         = aws_eks_addon.kube_proxy.addon_version
    pod_identity_agent = aws_eks_addon.pod_identity_agent.addon_version
  }
}
