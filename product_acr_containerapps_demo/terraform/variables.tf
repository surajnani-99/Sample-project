variable "location" {
  type    = string
  default = "eastus"
}
variable "resource_group_name" {
  type    = string
  default = "rg-product-apps"
}
variable "acr_name" {
  type    = string
  default = "prodsvcacr" # must be globally unique
}
variable "containerapps_env_name" {
  type    = string
  default = "cae-product-env"
}
variable "product_service_name" {
  type    = string
  default = "product-service"
}
variable "product_db_name" {
  type    = string
  default = "product-db"
}
