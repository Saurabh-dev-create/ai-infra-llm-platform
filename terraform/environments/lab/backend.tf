terraform {
  backend "s3" {
    bucket       = "ai-infra-tfstate-882640845424-ap-south-1"
    key          = "lab/terraform.tfstate"
    region       = "ap-south-1"
    profile      = "ai-infra-lab"
    encrypt      = true
    use_lockfile = true
  }
}
