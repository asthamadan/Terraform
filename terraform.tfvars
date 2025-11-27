subscription_id     = "89ca8dd6-bd47-430e-921c-f254bcce24d9"
resource_group_name = "Test_RG1"
location ="West Europe"
vnet_resource_group_name = "Test_RG1"
vnet_name          = "Test_Vnet1"
subnet_name        = "default"
vm_name            = "slazwintest01"
vm_size            = "Standard_F4s_v2"
admin_username     = "adminuser"
existing_key_vault_name = "slazkeyvault"
existing_key_vault_rg_name = "Test_RG1"


tags = {
    "NAME"              = "VM" 
    "AGENT"             = "YES" 

}