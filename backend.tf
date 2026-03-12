terraform {
  backend "s3" {
    bucket         = "prashant-terraform-state-2026"
    key            = "terraform/state.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform_lock_table"
  }
}
