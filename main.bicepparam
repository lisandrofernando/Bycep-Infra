using 'main.bicep'

param storage_account_name = 'ema2018'
param adminuser = 'azureuser'
param adminpassword = 'Azuredevops@1234'
param location_name = 'eastus'        // not used by template; locations are per-vnet params
param virtual_machine_name = 'deepvision-vm' // example; template uses vmAName/vmBName
param virtual_machine_size = 'Standard_D2s_v3'





