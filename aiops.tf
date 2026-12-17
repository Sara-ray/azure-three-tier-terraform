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