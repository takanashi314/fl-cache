terraform {
  required_version = "~> 1.17"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }

  # バケット名は環境ごとに違うので、init 時に -backend-config で渡す
  backend "gcs" {
    prefix = "fl-cache"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
