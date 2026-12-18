# TerraformAzure: VM Windows endurecida no Azure

[![terraform-ci](https://github.com/Null-bin/TerraformAzure/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/Null-bin/TerraformAzure/actions/workflows/terraform-ci.yml)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

Provisiona uma VM **Windows Server 2022** em **Brazil South**, com disco Premium SSD, **Trusted Launch** (Secure Boot + vTPM), NSG restritivo e pós-configuração via **Custom Script Extension**, sem portas de gerenciamento expostas.

## O que é criado

| Recurso | Detalhe |
|---|---|
| Resource Group, VNet e Subnet | `10.0.0.0/16` / `10.0.1.0/24` |
| **NSG** na subnet | RDP (3389) **somente** de `allowed_rdp_cidrs`; HTTP (80) opcional de `allowed_http_cidrs`; o resto é negado |
| VM Windows (`Standard_D2s_v3`) | Gen2, Secure Boot, vTPM, atualizações automáticas, Premium SSD 128 GB |
| Senha do administrador | Gerada pelo Terraform (`random_password`, 24 caracteres), ou informada por você |
| Custom Script Extension | Cria `C:\Dados`, compartilha com privilégio mínimo e instala o IIS |

## Decisões de segurança

- **Nenhuma senha no código.** Por padrão o Terraform gera uma senha forte, que fica só no state.
- **Sem WinRM na internet.** A versão anterior usava provisioner WinRM em HTTP (5985) pelo IP público. Agora o script roda pelo agente da VM, enviado criptografado em `protected_settings`.
- **RDP restrito por IP.** `allowed_rdp_cidrs` é obrigatório e rejeita `0.0.0.0/0`.
- **Compartilhamento com privilégio mínimo.** Administradores têm controle total, usuários autenticados só leitura (antes era `Everyone: FullAccess`), e o SMB é criptografado.
- **Hostname definido pelo Terraform** (`computer_name`), sem `Rename-Computer -Restart` no meio do script.

## Como usar

```bash
cp terraform.tfvars.example terraform.tfvars   # informe seu IP em allowed_rdp_cidrs
terraform init
terraform plan
terraform apply

terraform output vm_public_ip
terraform output -raw vm_admin_password
```

Conecte com `mstsc /v:<vm_public_ip>`.

## Variáveis principais

| Variável | Obrigatória | Padrão |
|---|---|---|
| `allowed_rdp_cidrs` | **sim** | – |
| `allowed_http_cidrs` | não | `[]` (HTTP fechado) |
| `admin_password` | não | gerada automaticamente |
| `admin_username` | não | `azureadmin` |
| `vm_size` | não | `Standard_D2s_v3` |
| `computer_name` | não | `SRV-SAO-PAULO` |

## CI/CD

Cada push e PR executa `terraform fmt`, `validate` e **Checkov**, com os resultados publicados no **GitHub Code Scanning** (SARIF). O Dependabot mantém providers e actions atualizados, e as actions são fixadas por SHA.

Exceções do Checkov ficam documentadas no próprio código (`#checkov:skip=...` com justificativa).

## Para produção

- Troque o IP público por **Azure Bastion** ou acesso Just-in-Time do Defender for Cloud.
- Use backend remoto para o state (Storage Account com criptografia, RBAC e lock).
- Habilite *encryption at host*, Azure Backup e envio de logs para o Log Analytics.

## Licença

[MIT](LICENSE)
