# Session 08 pattern: one minikube cluster created by Terraform.
#   terraform init
#   terraform workspace new dev     (once)
#   terraform workspace select dev
#   terraform plan -var-file=dev.tfvars
#   terraform apply -var-file=dev.tfvars

terraform {
  required_version = "~> 1.17.0"

  required_providers {
    minikube = {
      source  = "scott-the-programmer/minikube"
      version = "~> 0.8.0"
    }
  }
}

provider "minikube" {
  kubernetes_version = var.kubernetes_version
}