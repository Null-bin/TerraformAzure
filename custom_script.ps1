# ==============================
# custom_script.ps1
# Executado pela Custom Script Extension (como SYSTEM) após o provisionamento.
# O hostname já é definido pelo Terraform (computer_name), então o script
# não reinicia a VM no meio da execução.
# ==============================
$ErrorActionPreference = 'Stop'

# 1. Cria a pasta de dados
$folderPath = 'C:\Dados'
if (-not (Test-Path -Path $folderPath)) {
    New-Item -Path $folderPath -ItemType Directory | Out-Null
    Write-Output "Pasta $folderPath criada."
} else {
    Write-Output "Pasta $folderPath já existe."
}

# 2. Compartilha a pasta com privilégio mínimo
#    Administradores: controle total | Usuários autenticados: somente leitura
#    (nada de "Everyone/FullAccess")
$shareName = 'Dados'
if (-not (Get-SmbShare -Name $shareName -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name $shareName -Path $folderPath `
        -FullAccess 'BUILTIN\Administrators' `
        -ReadAccess 'NT AUTHORITY\Authenticated Users' `
        -EncryptData $true | Out-Null
    Write-Output "Compartilhamento $shareName criado."
} else {
    Write-Output "Compartilhamento $shareName já existe."
}

# 3. Instala o IIS (site padrão na porta 80; a pasta de dados NÃO é publicada na web)
if (-not (Get-WindowsFeature -Name Web-Server).Installed) {
    Write-Output 'Instalando IIS...'
    Install-WindowsFeature -Name Web-Server -IncludeManagementTools | Out-Null
}

Write-Output 'Pós-configuração concluída.'
