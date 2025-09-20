# mi-vm-azure (modular Terraform)

Este repositorio contiene una versión modular y más mantenible de la infraestructura que describe una VM Linux en Azure. Se creó una demo completa y reproducible en el workspace `demo-modular` para verificar el flujo.

Principales mejoras:
- Separación en módulos: `modules/network` y `modules/vm`.
- Variables y tags centralizados.
- Soporte para autenticación por clave SSH (recomendado) o contraseña como fallback.
- Plantilla de backend remoto comentada para habilitar Azure Storage como backend gestionado.

Contenido y objetivos
- Modularizar la infraestructura para facilitar reutilización y pruebas.
- Fomentar buenas prácticas: backend remoto, claves SSH, CI, separación de responsabilidades.

Pasos para desplegar (local):

1. Instalar Terraform >= 1.0
2. Configurar credenciales de Azure (az login o AZURE_ env vars)
3. (Opcional pero recomendado) Crear un Storage Account y Container para el backend remoto. Luego descomentar y completar la sección `backend "azurerm"` en `main.tf`.
4. Copiar `terraform.tfvars.sample` a `terraform.tfvars` y personalizar valores (especialmente `ssh_public_key` o `admin_password`).
5. Ejecutar:

```bash
terraform init
terraform workspace new demo-modular
terraform plan -var-file=terraform.tfvars -out=plan.tfplan
terraform apply -input=false "plan.tfplan"
```

Buenas prácticas:
- Usar claves SSH en lugar de contraseñas.
- Habilitar backend remoto con bloqueo de estado.
- Guardar secretos (como `admin_password`) en un vault, no en VCS.
# AzFunctions-tf (mi-vm-azure)

Este repositorio contiene una configuración mínima de Terraform para desplegar una máquina virtual Linux en Azure con los recursos básicos: grupo de recursos, red virtual, subred, IP pública, NIC, NSG y la VM.

Ejecución reproducida (comandos que ejecutamos)

1) Login en Azure

```bash
az login
# o exportar variables de un Service Principal en CI
```

2) Inicializar Terraform

```bash
terraform init
```

3) Crear workspace demo (aislado)

```bash
terraform workspace new demo-modular
```

4) (Demo) Generar clave SSH temporal y usarla en terraform.tfvars

```bash
ssh-keygen -t rsa -b 2048 -f ./.demo_id_rsa -N "" -C "demo-key"
# copiar ./.demo_id_rsa.pub -> terraform.tfvars (ssh_public_key)
```

5) Planear y guardar plan

```bash
terraform plan -var-file=terraform.tfvars -out=plan.tfplan
```

6) Aplicar plan (se ejecutó en esta sesión de demo)

```bash
terraform apply -input=false "plan.tfplan"
```

7) Comprobar outputs

```bash
terraform output public_ip
terraform output vm_id
```

Evidencias y capturas

Realicé los siguientes prompts (en este orden):

- `image.png`
- `image copy.png`
- `image copy 2.png`
- `image copy 3.png`
- `image copy 4.png`

Explicación breve de lo realizado (por cada prompt/acción):

- Generación de clave SSH de demo: `ssh-keygen -t rsa -b 2048 -f ./.demo_id_rsa -N "" -C "demo-key"` — se creó el par de claves y se añadió la pública a `terraform.tfvars` para la demo.
- Inicialización de Terraform: `terraform init` — inicializa providers y módulos.
- Workspace aislado: `terraform workspace new demo-modular` — para no tocar el estado por defecto.
- Generación de plan: `terraform plan -var-file=terraform.tfvars -out=plan.tfplan` — se evaluaron los cambios a aplicar.
- Aplicación segura del plan: `terraform apply -input=false "plan.tfplan"` — se aplicó el plan guardado y se crearon los recursos (RG, VNet, Subnet, Public IP, NSG, NIC, VM).

Los archivos de imagen referencian las salidas y capturas generadas durante esas acciones. Si deseas que incruste las imágenes dentro del README usando esos archivos con nombres exactos, indícamelo y las referencio en el bloque anterior.

Buenas prácticas detalladas

1) Backend remoto y bloqueo de estado

- Crear un resource group y storage account para el backend:

```bash
az group create -n rg-terraform-backend -l eastus
az storage account create -n stterraformstate123 -g rg-terraform-backend --sku Standard_LRS
az storage container create -n tfstate --account-name stterraformstate123
```

- Añadir en `main.tf` o `backend.tf` el bloque (completando valores):

```hcl
backend "azurerm" {
   resource_group_name  = "rg-terraform-backend"
   storage_account_name = "stterraformstate123"
   container_name       = "tfstate"
   key                  = "mi-vm-azure.terraform.tfstate"
}
```

Entonces ejecutar:

```bash
terraform init -reconfigure
```

2) Gestión de secretos
- No versionar `terraform.tfvars` ni las claves privadas.
- Usar Azure Key Vault o variables de entorno en la CI para pasar secrets.

3) Seguridad de acceso (SSH)
- Evitar `source_address_prefix = "*"` en NSG. Usa tu IP pública o un rango corporativo. Ejemplo variable `allowed_ssh_cidr` en `variables.tf`.
- Alternativa: usar Azure Bastion para acceder sin abrir SSH en Internet.

4) CI y revisión de cambios
- Crear un workflow de GitHub Actions para:
   - `terraform fmt -check`
   - `terraform init` (con backend de prueba o usando token securely)
   - `terraform validate`
   - `terraform plan` (guardar artefacto)

5) Observabilidad y hardening
- Habilitar boot diagnostics, Azure Monitor y Log Analytics para la VM en producción.

Estructura de módulos (contratos rápidos)

- modules/network
   - inputs: prefix, location, resource_group_name, address_space, subnet_prefix, tags
   - outputs: subnet_id, public_ip_id, public_ip_address, nsg_id

- modules/vm
   - inputs: prefix, location, resource_group_name, subnet_id, public_ip_id, nsg_id, admin_username, ssh_public_key, admin_password, vm_size, tags
   - outputs: vm_id, nic_id

Verificaciones que ejecuté

- `terraform init` -> OK
- `terraform validate` -> OK
- `terraform plan -var-file=terraform.tfvars -out=plan.tfplan` -> OK
- `terraform apply -input=false "plan.tfplan"` -> OK (8 recursos creados). Outputs: `public_ip` y `vm_id`.

Operaciones siguientes (puedo implementar ahora)

- (A) Crear script `scripts/create-backend-az.sh` y configurar backend `azurerm` + migrar estado local.
- (B) Añadir `workflows/terraform.yml` para GitHub Actions (fmt/validate/plan).
- (C) Añadir variable `allowed_ssh_cidr` y restringir NSG a ese CIDR, aplicar cambio.
- (D) Quitar claves demo del workspace y documentar cómo subir tu clave.

Indica cuál(s) de las operaciones anteriores quieres que implemente y lo hago.

Resumen de recursos creados
- azurerm_resource_group.rg -> Grupo de recursos `rg-demo` en `East US`
- azurerm_virtual_network.vnet -> VNet `vnet-demo` (10.0.0.0/16)
- azurerm_subnet.subnet -> Subnet `subnet-demo` (10.0.1.0/24)
- azurerm_public_ip.public_ip -> IP pública `public-ip-demo` (Static, Standard)
- azurerm_network_security_group.nsg -> NSG `nsg-demo` con regla SSH (puerto 22)
- azurerm_network_interface.nic -> Interfaz de red `nic-demo` con IP pública
- azurerm_linux_virtual_machine.vm -> VM Linux `vm-demo` (Ubuntu 20.04 LTS)

Variables
- `admin_username` (string) – usuario administrador (por defecto `adminuser`)
- `admin_password` (string, sensitive) – contraseña del administrador (no tiene default)

Cómo ejecutar (paso a paso)

Requisitos previos
- Tener una cuenta de Azure y las credenciales configuradas localmente (por ejemplo con `az login`).
- Tener instalado Terraform (v1.0+ compatible con provider azurerm ~>3.0)

Pasos

1. Clona (o usa) este repositorio en tu máquina:

   git clone https://github.com/Dantesiio/AzFuncitions-tf.git
   cd AzFuncitions-tf

2. Inicializa Terraform:

   terraform init

3. Revisa el plan de ejecución (reemplaza el valor de `admin_password` con uno seguro):

   terraform plan -var="admin_password=TuPasswordSeguro" -var="admin_username=adminuser"

4. Aplica los cambios para crear los recursos:

   terraform apply -var="admin_password=TuPasswordSeguro" -var="admin_username=adminuser"

   Confirma escribiendo `yes` cuando Terraform lo solicite.

5. Al finalizar, Terraform mostrará el output `public_ip`. Puedes usar esa IP para conectarte por SSH:

   ssh adminuser@<public_ip>

6. Para destruir los recursos cuando ya no los necesites:

   terraform destroy -var="admin_password=TuPasswordSeguro" -var="admin_username=adminuser"

Buenas prácticas y notas
- No subas nunca archivos de estado ni el archivo `terraform.tfvars` con contraseñas en repositorios públicos.
- Si prefieres usar autenticación por clave SSH, modifica la definición de la VM para usar `admin_ssh_key` en lugar de `admin_password`.

Problemas comunes
- Error de autenticación: asegúrate de ejecutar `az login` o configurar un Service Principal con las variables de entorno requeridas por AzureRM.
- Regiones/quotas: cambiar `location` o el tamaño de la VM (`size`) si la suscripción no permite `Standard_B1s` en la región seleccionada.

Contacto
Si necesitas ayuda adicional, responde en el repositorio o contacta al autor.
# AzFuncitions-tf
