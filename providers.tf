terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "tfstatesara2026"
    container_name       = "tfstate"
    key                  = "three-tier-dev.tfstate"
  }
}

provider "azurerm" {
  features {}
  subscription_id = "7d8e07cd-2292-4186-ab55-7b56986ba9d4"
}