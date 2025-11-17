output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}
output "product_service_fqdn" {
  value = azurerm_container_app.product_service.latest_revision_fqdn
}
