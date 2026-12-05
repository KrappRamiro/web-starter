# Creates the R2 bucket that holds the OpenTofu state of every site made
# from web-starter. Run once per Cloudflare account, before the first site:
#
#   cd bootstrap && tofu init && tofu apply
#
# Its own state stays local (bootstrap/terraform.tfstate, gitignored): a
# bucket cannot hold the state that creates it. If that file is lost, the
# bucket keeps working; import it back with
#   tofu import cloudflare_r2_bucket.state '<account_id>/krapp-tofu-state/default'
terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5"
    }
  }
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "cloudflare_account_id" {
  type      = string
  sensitive = true
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "cloudflare_r2_bucket" "state" {
  account_id = var.cloudflare_account_id
  name       = "krapp-tofu-state"
}
