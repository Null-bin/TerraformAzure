# Alterar hostname
Rename-Computer -NewName "SRV-SAO-PAULO" -Force -Restart

# Criar diretório
New-Item -ItemType Directory -Path "C:\Dados" -Force

# Compartilhar diretório
New-SmbShare -Name "Dados" -Path "C:\Dados" -FullAccess "Everyone"

# Instalar recurso extra: IIS
Install-WindowsFeature -name Web-Server -IncludeManagementTools

Write-Host "Configuração inicial concluída."
