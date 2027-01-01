variable "kubernetes_version" {
  description = "Kubernetes version minikube starts (same as session 08)."
  type        = string
  default     = "v1.37.2"
}

variable "nodes" {
  description = "Number of minikube nodes (1 control plane only, no extra workers)."
  type        = number
  default     = 1
}

variable "cpus" {
  description = "CPUs given to the minikube node (docker driver)."
  type        = string
  default     = "2"
}

variable "memory" {
  description = "Memory given to the minikube node, with unit (for example 3072mb)."
  type        = string
  default     = "3072mb"
}

variable "cni" {
  description = "CNI plugin. Calico enforces NetworkPolicies, which the project requires."
  type        = string
  default     = "calico"
}