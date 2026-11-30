variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "namespace" {
  description = "Karpenter controller namespace"
  type        = string
  default     = "karpenter"
}

variable "service_account" {
  description = "Karpenter controller service account"
  type        = string
  default     = "karpenter"
}
