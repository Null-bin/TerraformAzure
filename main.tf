locals {
  admin_password = coalesce(var.admin_password, random_password.admin.result)
}

# Senha forte gerada pelo Terraform quando nenhuma é informada.
# Fica apenas no state: proteja o state (backend remoto com criptografia e RBAC).
resource "random_password" "admin" {
  length           = 24
  special          = true
  override_special = "!@#%*()-_=+[]{}:?"
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
}

#############################
# 1 – Resource Group
#############################
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.region
  tags     = var.tags
}

#############################
# 2 – Virtual Network + Subnet
#############################
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

#############################
# 3 – Network Security Group
#############################
# Tudo que não for explicitamente liberado aqui é bloqueado pela regra
# padrão DenyAllInBound do Azure. WinRM (5985/5986) não é exposto.
resource "azurerm_network_security_group" "nsg" {
  name                = "${var.vm_name}-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-RDP-From-Trusted"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefixes    = var.allowed_rdp_cidrs
    destination_address_prefix = "*"
  }

  dynamic "security_rule" {
    for_each = length(var.allowed_http_cidrs) > 0 ? [1] : []
    content {
      name                       = "Allow-HTTP-From-Trusted"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefixes    = var.allowed_http_cidrs
      destination_address_prefix = "*"
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "subnet_nsg" {
  subnet_id                 = azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

#############################
# 4 – Public IP
#############################
resource "azurerm_public_ip" "pub_ip" {
  name                = "${var.vm_name}-pubip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

#############################
# 5 – Network Interface
#############################
resource "azurerm_network_interface" "nic" {
  #checkov:skip=CKV_AZURE_119:IP público intencional para RDP; o NSG restringe o acesso a allowed_rdp_cidrs. Em produção, prefira Azure Bastion.
  name                = "${var.vm_name}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pub_ip.id
  }
}

#############################
# 6 – Windows VM (Premium SSD, Trusted Launch)
#############################
resource "azurerm_windows_virtual_machine" "vm" {
  #checkov:skip=CKV_AZURE_151:Encryption at host exige registro da feature na assinatura; discos já usam SSE com chave gerenciada pela plataforma.
  #checkov:skip=CKV_AZURE_50:A Custom Script Extension é intencional: substitui o provisioner WinRM sem expor portas de gerenciamento.
  name                = var.vm_name
  computer_name       = var.computer_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = local.admin_password
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  provision_vm_agent       = true
  enable_automatic_updates = true
  patch_mode               = "AutomaticByOS"
  secure_boot_enabled      = true
  vtpm_enabled             = true
  tags                     = var.tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.disk_size_gb
  }

  # Windows Server 2022 Gen2 (necessário para Secure Boot e vTPM)
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-g2"
    version   = "latest"
  }

  depends_on = [azurerm_subnet_network_security_group_association.subnet_nsg]
}

#############################
# 7 – Pós-configuração via Custom Script Extension
#############################
# O script vai em protected_settings (criptografado, não aparece no portal
# nem nos logs da extensão) e roda pelo agente da VM: nenhuma porta de
# gerenciamento precisa ficar aberta.
resource "azurerm_virtual_machine_extension" "custom_script" {
  name                       = "post-config"
  virtual_machine_id         = azurerm_windows_virtual_machine.vm.id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true
  tags                       = var.tags

  protected_settings = jsonencode({
    commandToExecute = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ${textencodebase64(file("${path.module}/custom_script.ps1"), "UTF-16LE")}"
  })
}
