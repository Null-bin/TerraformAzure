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
  description = "Usuário administrador local da VM."
  type        = string
  default     = "azureadmin"

  validation {
    condition     = !contains(["admin", "administrator", "administrador", "root", "user", "guest"], lower(var.admin_username))
    error_message = "Use um nome de administrador não óbvio (o Azure também rejeita nomes reservados)."
  }
}

variable "admin_password" {
  description = "Senha do administrador. Deixe null para o Terraform gerar uma senha aleatória forte (recomendado)."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.admin_password == null || length(coalesce(var.admin_password, "x")) >= 16
    error_message = "Se informar a senha, use pelo menos 16 caracteres."
  }
}

variable "allowed_rdp_cidrs" {
  description = "Faixas de IP (CIDR) autorizadas a acessar RDP (3389). Ex.: [\"203.0.113.10/32\"]. Obrigatório e nunca 0.0.0.0/0."
  type        = list(string)

  validation {
    condition = length(var.allowed_rdp_cidrs) > 0 && alltrue([
      for c in var.allowed_rdp_cidrs : can(cidrhost(c, 0)) && !contains(["0.0.0.0/0", "*", "Internet", "Any"], c)
    ])
    error_message = "Informe ao menos um CIDR válido e específico; 0.0.0.0/0 não é permitido."
  }
}

variable "allowed_http_cidrs" {
  description = "Faixas de IP (CIDR) autorizadas a acessar o IIS na porta 80. Lista vazia = HTTP fechado."
  type        = list(string)
  default     = []
}

variable "vm_size" {
  description = "SKU da VM (precisa suportar Trusted Launch / Gen2)."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "vm_name" {
  description = "Nome do recurso da VM no Azure."
  type        = string
  default     = "srv-sao-paulo"
}

variable "computer_name" {
  description = "Hostname do Windows (máx. 15 caracteres)."
  type        = string
  default     = "SRV-SAO-PAULO"

  validation {
    condition     = length(var.computer_name) <= 15
    error_message = "O hostname do Windows aceita no máximo 15 caracteres."
  }
}

variable "disk_size_gb" {
  description = "Tamanho do disco OS (em GB)."
  type        = number
  default     = 128
}

variable "tags" {
  description = "Tags aplicadas a todos os recursos."
  type        = map(string)
  default = {
    environment = "dev"
    owner       = "team-iaas"
    managed_by  = "terraform"
  }
}
