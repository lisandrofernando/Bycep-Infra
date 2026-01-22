@description('Name of the storage account')
param storage_account_name string = 'defaultValue'

@description('Location for all resources.')
param location string = resourceGroup().location

var tags = {
  Project: 'ARMTemplates'
  Environment: 'Development'
  displayName: storage_account_name
}

resource storage_account_name_resource 'Microsoft.Storage/storageAccounts@2015-06-15' = {
  name: storage_account_name
  location: resourceGroup().location
  tags: tags
  properties: {
    accountType: 'Standard_LRS'
  }
}

output storageAccountName string = storage_account_name
