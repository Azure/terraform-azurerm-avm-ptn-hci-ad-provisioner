terraform {
  required_version = "~> 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "azurerm" {
  subscription_id = local.subscription_id
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

## Section to provide a random Azure region for the resource group
# This allows us to randomize the region for the resource group.
module "regions" {
  source  = "Azure/avm-utl-regions/azurerm"
  version = "0.15.0"

  location         = "eastus"
  enable_telemetry = var.enable_telemetry
  is_recommended   = true
  use_cached_data  = true
}

# This allows us to randomize the region for the resource group.
resource "random_integer" "region_index" {
  max = length(module.regions.regions) - 1
  min = 0
}

## End of section to provide a random Azure region for the resource group

# This ensures we have unique CAF compliant names for our resources.
module "naming" {
  source  = "Azure/avm-utl-naming/azure"
  version = "0.3.0"
}

# This is the module call
module "test" {
  source = "../../"

  adou_path                = local.adou_path
  dc_ip                    = var.dc_ip
  deployment_user          = var.deployment_user
  deployment_user_password = var.deployment_user_password
  domain_admin_password    = var.domain_admin_password
  domain_admin_user        = var.domain_admin_user
  domain_fqdn              = "jumpstart.local"
  # source             = "Azure/avm-ptn-hci-ad-provisioner/azurerm"
  # ...
  resource_group_name   = local.resource_group_name
  authentication_method = "Credssp"
  # Beginning of specific varible for virtual environment
  dc_port          = 6985
  enable_telemetry = var.enable_telemetry # see variables.tf
  location         = var.location
}
