output "vm_public_ip" {
  description = "Endereço IP público da VM (RDP liberado apenas para allowed_rdp_cidrs)."
  value       = azurerm_public_ip.pub_ip.ip_address
}

output "vm_admin_username" {
  description = "Usuário administrador da VM."
  value       = var.admin_username
}

output "vm_admin_password" {
  description = "Senha do administrador. Leia com: terraform output -raw vm_admin_password"
  value       = local.admin_password
  sensitive   = true
}

output "vm_hostname" {
  description = "Hostname do Windows."
  value       = azurerm_windows_virtual_machine.vm.computer_name
}
