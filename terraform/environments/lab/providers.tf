provider "aws" {
  region  = "ap-south-1"
  profile = "ai-infra-lab"

  default_tags {
    tags = {
      Project     = "AI-Infra-Lab"
      Environment = "Lab"
      ManagedBy   = "Terraform"
    }
  }
}
