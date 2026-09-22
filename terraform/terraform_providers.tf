terraform {
  required_providers {
    github = {
      source = "integrations/github"
    }
    hydra = {
      source = "DeterminateSystems/hydra"
    }
    sops = {
      source = "carlpett/sops"
    }
    tfe = {
      source = "hashicorp/tfe"
    }
  }
}

ephemeral "sops_file" "nix-community" {
  source_file = "secrets.yaml"
}

provider "github" {
  # admin provides their own token
  owner = "nix-community"
}

variable "hydra_admin_password" {
  ephemeral = true
  sensitive = true
}

provider "hydra" {
  host     = "https://hydra.nix-community.org"
  password = var.hydra_admin_password
  username = "admin"
}
