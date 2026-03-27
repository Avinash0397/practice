provider "aws" {
  region = "us-east-1"
}

module "networking" {
  source              = "./modules/networking"
  vpc_cidr            = "10.0.0.0/16"
  public_subnet_cidr  = "10.0.1.0/24"
  availability_zone   = "us-east-1a"
  name_prefix         = "vault"
}

module "security" {
  source      = "./modules/security"
  vpc_id      = module.networking.vpc_id
  name_prefix = "vault"
}

module "compute" {
  source             = "./modules/compute"
  ami_id             = "ami-12345678"
  instance_type      = "t2.micro"
  key_name           = "key"
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.security.vault_sg_id]
  instance_name      = "vault-server"
  user_data          = file("${path.module}/install-vault.sh")
}