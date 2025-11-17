# Step-by-step guide: Azure DevOps pipeline -> ACR -> Container Apps (Terraform infra)

This package includes:
- A minimal Spring Boot `product-service` app.
- A `Dockerfile` to build the app.
- Terraform code to provision Resource Group, ACR, Container Apps environment, two container apps, and role assignments.
- An `azure-pipelines.yml` that builds the jar, builds & pushes the image to ACR, and updates the Container App.

## Prerequisites
1. Azure subscription and permissions to create resources.
2. Azure DevOps organization and project.
3. An Azure Resource Manager service connection in Azure DevOps (Project settings -> Service connections).
4. ACR service connection (or use the same ARM service connection and use `az acr login`).
5. Terraform installed locally if you plan to run `terraform apply` from your machine (optional: run in Azure Cloud Shell).

## Quick steps

### 1. Provision infra with Terraform
- Edit `terraform/variables.tf` or create `terraform/terraform.tfvars` with your chosen names (location, acr_name, resource group).
- From your machine (after `az login` and selecting subscription) run:
  ```
  cd terraform
  terraform init
  terraform apply
  ```
- Note the output `acr_login_server` and `product_service_fqdn`.

### 2. Set up Azure DevOps service connections
- In Project Settings -> Service connections:
  - Create an **Azure Resource Manager** service connection (for `AzureServiceConnection` used in the pipeline).
  - Create a **Docker Registry / Container Registry** service connection tied to your ACR (see name `ACRServiceConnection` in the pipeline). Alternatively, use the ARM connection + AzureCLI to `az acr login`.

### 3. Create pipeline
- In Azure DevOps, create a YAML pipeline and point it to the `azure-pipelines.yml` in this repo.
- Replace placeholder variables in the pipeline or define them in pipeline variables (ACR_NAME, RESOURCE_GROUP, CONTAINERAPPS_ENV_NAME).

### 4. Run pipeline
- Commit & push to `main` branch. Pipeline triggers on push to main.
- Pipeline stages:
  - Build: `mvn package`
  - Build & push image to ACR (tagged with build id)
  - Deploy: `az containerapp update` to point to new image

## Notes & best practices
- Use secrets to store passwords and sensitive data (Azure DevOps Library variable groups).
- Use immutable image tags (we use `$(Build.BuildId)`).
- For production, avoid embedding DB passwords in Terraform files; use Key Vault or Container App secrets.
- Ensure Container App identities have `AcrPull` role (Terraform provided in this package).
