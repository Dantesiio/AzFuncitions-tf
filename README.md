# AzFunctions-tf (mi-vm-azure)

Este repositorio contiene una configuración mínima de Terraform para desplegar una máquina virtual Linux en Azure con los recursos básicos: grupo de recursos, red virtual, subred, IP pública, NIC, NSG y la VM.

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
