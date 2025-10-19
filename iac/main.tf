provider "aws" {
  region = var.region
}

locals {
  zip_path = "${path.module}/../dist/function.zip"
}

module "lambda_api" {
  source   = "./modules/lambda_api"
  name     = var.service_name
  zip_path = local.zip_path

  env = {
    SERVICE_NAME = var.service_name
    LOG_LEVEL    = "INFO"
  }

  tags = {
    service = var.service_name
    env     = terraform.workspace
  }

  pc_amount = 0
}