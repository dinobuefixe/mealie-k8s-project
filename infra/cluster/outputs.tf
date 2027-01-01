output "cluster_name" {
  description = "minikube profile name of this workspace."
  value       = minikube_cluster.project.cluster_name
}

output "host" {
  description = "Address of the cluster API server."
  value       = minikube_cluster.project.host
}

output "client_certificate" {
  description = "Client certificate for the API server (sensitive)."
  value       = minikube_cluster.project.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Client key for the API server (sensitive)."
  value       = minikube_cluster.project.client_key
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "CA certificate of the API server (sensitive)."
  value       = minikube_cluster.project.cluster_ca_certificate
  sensitive   = true
}