terraform {
  backend "s3" {
    bucket       = "tf-state-hybrid-retail-fatih-2026"
    key          = "dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
