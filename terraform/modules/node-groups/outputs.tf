output "cpu_node_group_name" {
  description = "CPU managed node group name"
  value       = aws_eks_node_group.cpu.node_group_name
}

output "gpu_node_group_name" {
  description = "GPU managed node group name"
  value       = aws_eks_node_group.gpu.node_group_name
}

output "gpu_desired_size" {
  description = "Configured GPU node count"
  value       = var.gpu_desired_size
}
