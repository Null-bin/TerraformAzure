#############################
# 1 – Resource Group
#############################
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.region
}

#############################
# 2 – Virtual Network + Subnet
#############################
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

#############################
# 3 – Public IP
#############################
resource "azurerm_public_ip" "pub_ip" {
  name                = "${var.vm_name}-pubip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"] # opcional, para alta disponibilidade
}

#############################
# 4 – Network Interface
#############################
resource "azurerm_network_interface" "nic" {
  name                = "${var.vm_name}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pub_ip.id
  }
}

#############################
# 5 – Windows VM (Premium SSD)
#############################
resource "azurerm_windows_virtual_machine" "vm" {
  name                = var.vm_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  # Disco OS – Premium SSD
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.disk_size_gb
  }

  # Image Windows Server 2022 (ajuste conforme necessidade)
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }

  # Custom Script Extension – roda o PowerShell que você descreveu
  depends_on = [azurerm_network_interface.nic]

  provisioner "file" {
    source      = "${path.module}/custom_script.ps1"
    destination = "C:\\Temp\\custom_script.ps1"
    connection {
      type     = "winrm"
      host     = azurerm_public_ip.pub_ip.ip_address
      user     = var.admin_username
      password = var.admin_password
      https    = false
      port     = 5985
    }
  }

  provisioner "remote-exec" {
    inline = [
      "powershell -ExecutionPolicy Bypass -File C:\\Temp\\custom_script.ps1"
    ]
    connection {
      type     = "winrm"
      host     = azurerm_public_ip.pub_ip.ip_address
      user     = var.admin_username
      password = var.admin_password
      https    = false
      port     = 5985
    }
  }

  # Opcional: Azure VM Extension (mais robusto)
  #resource "azurerm_virtual_machine_extension" "custom_script" {
  #  name                 = "customscript"
  #  virtual_machine_id   = azurerm_windows_virtual_machine.vm.id
  #  publisher            = "Microsoft.Compute"
  #  type                 = "CustomScriptExtension"
  #  type_handler_version = "1.10"
  #
  #  settings = <<SETTINGS
  #    {
  #      "commandToExecute": "powershell -ExecutionPolicy Unrestricted -File C:\\Temp\\custom_script.ps1"
  #    }
  #SETTINGS
  #
  #  protected_settings = <<PROTECTED
  #    {
  #      "script": "${base64encode(file("${path.module}/custom_script.ps1"))}"
  #    }
  #PROTECTED
  #}
}
