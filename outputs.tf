output "vm_public_ip" {
  description = "Endereço IP público da VM."
  value       = azurerm_public_ip.pub_ip.ip_address
}

output "vm_admin_username" {
  description = "Usuário administrador da VM."
  value       = var.admin_username
}

output "vm_hostname" {
  description = "Hostname da VM (após script de customização)."
  value       = var.vm_name
}
