variable "resource_group_name" {
  description = "Nome do Resource Group."
  type        = string
  default     = "rg-azure-iaas-sao-paulo"
}

variable "region" {
  description = "Região Azure onde os recursos serão criados."
  type        = string
  default     = "Brazil South"
}

variable "vnet_name" {
  description = "Nome da Virtual Network."
  type        = string
  default     = "vnet-azure-iaas-sao-paulo"
}

variable "subnet_name" {
  description = "Nome da Subnet dentro da VNet."
  type        = string
  default     = "subnet-azure-iaas-sao-paulo"
}

variable "admin_username" {
  description = "Usuário administrador da VM."
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Senha do usuário administrador (alterar antes de usar em produção)."
  type        = string
  default     = "P@ssword123456!"
  sensitive   = true
}

variable "vm_size" {
  description = "SKU da VM (Standard, etc)."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "vm_name" {
  description = "Nome da VM dentro do Azure."
  type        = string
  default     = "srv-sao-paulo"
}

variable "disk_size_gb" {
  description = "Tamanho do disco OS (em GB)."
  type        = number
  default     = 128
}
