# The cluster name follows the workspace, so dev and prod are two separate minikube profiles.
resource "minikube_cluster" "project" {
  cluster_name = "mealie-${terraform.workspace}"
  driver       = "docker"
  nodes        = var.nodes
  cpus         = var.cpus
  memory       = var.memory

  # Calico so NetworkPolicies are enforced (brief, task 3).
  cni = var.cni

  # Rancher local-path storage as the only StorageClass. minikube enables
  # default-storageclass and storage-provisioner by default; both are turned off here,
  # because two default StorageClasses leave the PVCs of the database Pending (brief, watch out).
  addons = ["storage-provisioner-rancher"]
}