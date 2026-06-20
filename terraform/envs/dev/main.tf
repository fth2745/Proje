provider "aws" {
  region = "us-east-1"
}

module "network" {
  source             = "../../modules/aws-network"
  vpc_cidr           = "10.2.0.0/16"
  public_subnets     = ["10.2.1.0/24", "10.2.2.0/24"]
  private_subnets    = ["10.2.3.0/24", "10.2.4.0/24"]
  availability_zones = ["us-east-1a", "us-east-1b"]
}

module "compute" {
  source             = "../../modules/aws-compute"
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.public_subnet_ids
}
