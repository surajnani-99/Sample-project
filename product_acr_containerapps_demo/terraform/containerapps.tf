resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.resource_group_name}-law"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "env" {
  name                = var.containerapps_env_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  logs {
    log_analytics_workspaces = [azurerm_log_analytics_workspace.law.id]
  }
}

resource "azurerm_container_app" "product_service" {
  name                        = var.product_service_name
  resource_group_name         = azurerm_resource_group.rg.name
  location                    = azurerm_resource_group.rg.location
  container_app_environment_id = azurerm_container_app_environment.env.id

  identity {
    type = "SystemAssigned"
  }

  configuration {
    ingress {
      external_enabled = true
      target_port      = 8080
    }
  }

  template {
    container {
      name   = "product-service"
      image  = "${azurerm_container_registry.acr.login_server}/product-service:latest"
      cpu    = 0.5
      memory = "1.0Gi"
      env {
        name  = "SPRING_PROFILES_ACTIVE"
        value = "prod"
      }
    }
    scale {
      min_replicas = 1
      max_replicas = 2
    }
  }
}

resource "azurerm_container_app" "product_db" {
  name                        = var.product_db_name
  resource_group_name         = azurerm_resource_group.rg.name
  location                    = azurerm_resource_group.rg.location
  container_app_environment_id = azurerm_container_app_environment.env.id

  identity { type = "SystemAssigned" }

  template {
    container {
      name   = "product-db"
      image  = "postgres:15"
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name  = "POSTGRES_PASSWORD"
        value = "ChangeMe123!"
      }
    }
    scale {
      min_replicas = 1
      max_replicas = 1
    }
  }
}
