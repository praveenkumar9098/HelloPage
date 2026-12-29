variable "location" {
  description = "Azure region"
  type        = string
  default     = "canadacentral"
}

variable "node_vm_size" {
  description = "Size of the one AKS node (2 vCPUs)"
  type        = string
  default     = "Standard_D2s_v4"
}
