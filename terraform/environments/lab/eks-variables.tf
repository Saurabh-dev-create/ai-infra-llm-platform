variable "cluster_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.36"
}

variable "public_access_cidrs" {
  description = "Allowed public Kubernetes API CIDRs"
  type        = list(string)
}
