# HelloPage Azure resources: 1 resource group, 1 ACR, 1 small AKS cluster.
# Run from your laptop:  terraform init  ->  terraform plan  ->  terraform apply

terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
  # State is kept on your laptop (terraform.tfstate) to keep this project simple.
  # QuickNotes shows the team way: state in an Azure Storage Account.
}

provider "azurerm" {
  features {}
}

# A random ending, because ACR names must be unique in the whole of Azure
resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

# 1. Resource group: the folder that holds everything
resource "azurerm_resource_group" "rg" {
  name     = "rg-hellopage"
  location = var.location
}

# 2. Container registry: where the pipeline pushes our image
resource "azurerm_container_registry" "acr" {
  name                = "acrhellopage${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false # no shared password; access uses Azure roles
}

# 3. Kubernetes cluster: runs our container
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-hellopage"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  dns_prefix          = "hellopage"
  sku_tier            = "Free"

  default_node_pool {
    name       = "system"
    node_count = 1
    vm_size    = var.node_vm_size
  }

  identity {
    type = "SystemAssigned"
  }
}

# 4. Let the cluster download images from our ACR, with no password
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
