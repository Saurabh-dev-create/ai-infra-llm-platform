variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
}

variable "node_role_arn" {
  description = "IAM role ARN for worker nodes"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for worker nodes"
  type        = list(string)
}

variable "gpu_desired_size" {
  description = "Desired number of GPU worker nodes"
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 1, 2], var.gpu_desired_size)
    error_message = "GPU desired size must be 0, 1 or 2."
  }
}
