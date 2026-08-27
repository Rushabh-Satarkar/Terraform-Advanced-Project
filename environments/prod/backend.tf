terraform {
  backend "s3" {
    bucket         = "rsat-tf-state-2026-adv"
    key            = "env/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock-adv"
    encrypt        = true
  }
}
