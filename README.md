# AzureTerraform# 🚀 Provisionamento de VM IaaS no Azure (São Paulo)

Este repositório contém um conjunto de arquivos Terraform para aprovisionar uma máquina virtual (IaaS) no Microsoft Azure, na região **Brazil South (São Paulo)**, com disco SSD Premium e pós-configuração automatizada (hostname, criação de pastas, compartilhamento e instalação de recurso extra).

## 📂 Estrutura do projeto

azure-iaas/
│
├── main.tf # Infraestrutura Azure: RG, VNET, NIC, VM
├── variables.tf # Variáveis parametrizáveis
├── outputs.tf # Saídas importantes (ex: IP público)
└── custom_script.ps1 # Script PowerShell executado na inicialização

markdown
Copiar código

## 📝 O que este pacote faz

- Cria **Resource Group** e **Virtual Network**.
- Provisiona uma **VM Windows** tipo Standard com **Premium SSD**.
- Configura automaticamente:
  - **Hostname** (SRV-SAO-PAULO).
  - **Criação e compartilhamento de pasta C:\Dados**.
  - **Instalação do IIS** como feature adicional.
- Expõe o **IP público** da VM no `terraform output`.

## 🔧 Pré-requisitos

- Conta no Microsoft Azure com permissões para criar recursos.
- Terraform ≥ 1.3.
- Extensão Azure CLI configurada ou variáveis de ambiente para autenticação.
- PowerShell Core ou similar se quiser revisar o script localmente.

## ⚙️ Variáveis principais (`variables.tf`)

| Variável             | Descrição                                 | Exemplo                            |
|----------------------|-------------------------------------------|------------------------------------|
| `admin_username`     | Usuário administrador da VM               | `azureuser`                       |
| `admin_password`     | Senha administrador (alterar em produção) | `P@ssword123456!`                 |
| `region`             | Região Azure                              | `Brazil South`                    |
| `compartment_id`     | Não usado (Azure não requer)              |                                    |

> ## **Importante:** Altere a senha do administrador antes de usar em produção.

## 🚀 Como usar

1. **Clone** este repositório ou copie os arquivos para seu ambiente local.
2. Ajuste as variáveis no `variables.tf` ou crie um `terraform.tfvars` com seus valores.
3. Execute:
   ```bash
   terraform init
   terraform plan
   terraform apply
Ao final, o Terraform exibirá o IP público da VM:

Copiar código
Apply complete! Resources: X added.

Outputs:
vm_public_ip = 20.x.x.x
Acesse a VM pelo RDP utilizando o IP público e as credenciais definidas.

## custom_script.ps1
Este script é transferido automaticamente para a VM e executado no provisionamento.
Ele realiza:

Alteração do hostname para SRV-SAO-PAULO.

Criação da pasta C:\Dados.

Compartilhamento da pasta como \\<hostname>\Dados.

Instalação do IIS para teste rápido de serviço web.

## Boas práticas
Use Key Vault para senhas em produção.

Restrinja IPs de acesso no NSG.

Ajuste quotas de CPU/Disco de acordo com a carga prevista.

Para Linux, substitua azurerm_windows_virtual_machine por azurerm_linux_virtual_machine e adapte o script para Bash.

## 📝 Licença
Este exemplo é fornecido “como está”, sem garantias.
Adapte e utilize conforme as políticas de segurança do seu ambiente.
