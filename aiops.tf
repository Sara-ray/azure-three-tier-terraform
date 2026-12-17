import {
  to = azurerm_cognitive_account.openai
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.CognitiveServices/accounts/oai-three-tier-sara"
}

import {
  to = azurerm_cognitive_deployment.gpt_mini
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.CognitiveServices/accounts/oai-three-tier-sara/deployments/gpt-mini"
}

resource "azurerm_cognitive_account" "openai" {
  name                = "oai-three-tier-sara"
  location            = "eastus"
  resource_group_name = azurerm_resource_group.main.name
  kind                = "OpenAI"
  sku_name            = "S0"
}

resource "azurerm_cognitive_deployment" "gpt_mini" {
  name                 = "gpt-mini"
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4.1-mini"
    version = "2025-04-14"
  }

  sku {
    name     = "GlobalStandard"
    capacity = 1
  }
}
import {
  to = azurerm_storage_account.func
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.Storage/storageAccounts/stfuncsara2026"
}

import {
  to = azurerm_storage_container.func_package
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.Storage/storageAccounts/stfuncsara2026/blobServices/default/containers/app-package-funcaiopssara2-1020253"
}

import {
  to = azurerm_service_plan.func
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.Web/serverFarms/ASP-rgthreetierdev-0d75"
}

import {
  to = azurerm_application_insights.func
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.Insights/components/func-aiops-sara2"
}

import {
  to = azurerm_function_app_flex_consumption.aiops
  id = "/subscriptions/7d8e07cd-2292-4186-ab55-7b56986ba9d4/resourceGroups/rg-three-tier-dev/providers/Microsoft.Web/sites/func-aiops-sara2"
}

resource "azurerm_storage_account" "func" {
  name                     = "stfuncsara2026"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "func_package" {
  name                  = "app-package-funcaiopssara2-1020253"
  storage_account_id    = azurerm_storage_account.func.id
  container_access_type = "private"
}

resource "azurerm_service_plan" "func" {
  name                = "ASP-rgthreetierdev-0d75"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Linux"
  sku_name            = "FC1"
}

resource "azurerm_application_insights" "func" {
  name                = "func-aiops-sara2"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  application_type    = "web"

  lifecycle {
    ignore_changes = [workspace_id]
  }
}

resource "azurerm_function_app_flex_consumption" "aiops" {
  name                = "func-aiops-sara2"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.func.id

  storage_container_type      = "blobContainer"
  storage_container_endpoint  = "${azurerm_storage_account.func.primary_blob_endpoint}${azurerm_storage_container.func_package.name}"
  storage_authentication_type = "StorageAccountConnectionString"
  storage_access_key          = azurerm_storage_account.func.primary_access_key

  runtime_name           = "python"
  runtime_version        = "3.12"
  maximum_instance_count = 100
  instance_memory_in_mb  = 2048

  app_settings = {
    OPENAI_ENDPOINT   = azurerm_cognitive_account.openai.endpoint
    OPENAI_KEY        = azurerm_cognitive_account.openai.primary_access_key
    OPENAI_DEPLOYMENT = azurerm_cognitive_deployment.gpt_mini.name
    SLACK_WEBHOOK_URL = var.slack_webhook_url
  }

  site_config {
    application_insights_connection_string = azurerm_application_insights.func.connection_string
  }
}