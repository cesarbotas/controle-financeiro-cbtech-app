terraform {
  required_version = ">= 1.6.0"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }

  # Backend Terraform Cloud (remote state).
  # Ajuste a organização e o workspace conforme sua conta no app.terraform.io.
  # O token de API é fornecido pelo Actions via TF_API_TOKEN.
  backend "remote" {
    hostname     = "app.terraform.io"
    organization = "cbtech"
    workspaces {
      name = "controle-financeiro-cbtech-app"
    }
  }
}

provider "github" {
  token = var.github_token
  owner = var.owner
}
