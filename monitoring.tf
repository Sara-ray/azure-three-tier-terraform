resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-three-tier-dev"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_monitor_action_group" "main" {
  name                = "ag-three-tier-dev"
  resource_group_name = azurerm_resource_group.main.name
  short_name          = "threetier"

  email_receiver {
    name          = "sara"
    email_address = "saraapurohit@gmail.com"
  }

  webhook_receiver {
    name                    = "aiops-function"
    service_uri             = var.function_webhook_url
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "web_cpu" {
  name                = "alert-web-cpu-high"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [azurerm_linux_virtual_machine.web.id]
  description         = "Web VM CPU above 80%"
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}