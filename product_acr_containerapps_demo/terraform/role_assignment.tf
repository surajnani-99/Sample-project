data "azurerm_subscription" "current" {}

data "azurerm_role_definition" "acr_pull" {
  name = "AcrPull"
  scope = data.azurerm_subscription.current.id
}

resource "azurerm_role_assignment" "product_service_acr_pull" {
  scope              = azurerm_container_registry.acr.id
  role_definition_id = data.azurerm_role_definition.acr_pull.id
  principal_id       = azurerm_container_app.product_service.identity[0].principal_id
  depends_on         = [azurerm_container_app.product_service, azurerm_container_registry.acr]
}

resource "azurerm_role_assignment" "product_db_acr_pull" {
  scope              = azurerm_container_registry.acr.id
  role_definition_id = data.azurerm_role_definition.acr_pull.id
  principal_id       = azurerm_container_app.product_db.identity[0].principal_id
  depends_on         = [azurerm_container_app.product_db, azurerm_container_registry.acr]
}
