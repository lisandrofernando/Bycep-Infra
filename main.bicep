
param storage_account_name string
param location_name string
param virtual_machine_name string
param virtual_machine_size string
param adminuser string
@secure()
param adminpassword string


var virtual_network_name string = 'deepvision-vnet'
var virtual_network_address array = ['192.168.0.0/24']
var subnet_name string = 'deepvision-snet'
var subnet_address_prefix string = '192.168.0.0/24'
var network_security_group_name string = 'deepvision-nsg'
var public_ip_name string = 'deepvision-pip'
var network_interface_name string = 'deepvision-nic'






resource storageaccount 'Microsoft.Storage/storageAccounts@2021-02-01' = {
  name: storage_account_name
  location: location_name
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
}
resource virtualNetwork 'Microsoft.Network/virtualNetworks@2019-11-01' = {
  name: virtual_network_name
  location: location_name
  properties: {
    addressSpace: {
      addressPrefixes: virtual_network_address
    }
    subnets: [
      {
        name: subnet_name
        properties: {
          addressPrefix: subnet_address_prefix
          networkSecurityGroup: {
            id: networkSecurityGroup.id
          }
        }
      }
    ]
  }
}

resource networkSecurityGroup 'Microsoft.Network/networkSecurityGroups@2019-11-01' = {
  name: network_security_group_name
  location: location_name
  properties: {
    securityRules: [
      {
        name: 'RDP'
        properties: {
          description: 'RDP Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '3389'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 100
          direction: 'Inbound'
        }
      }
      {
        name: 'HTTP'
        properties: {
          description: 'HTTP Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 200
          direction: 'Inbound'
        }
      }
    ]
  }
}

// ...existing code...
resource publicIPAddress 'Microsoft.Network/publicIPAddresses@2019-11-01' = {
  name: public_ip_name
  location: location_name
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}
// ...existing code...

resource networkInterface 'Microsoft.Network/networkInterfaces@2020-11-01' = {
  name: network_interface_name
  location: location_name
  properties: {
    ipConfigurations: [
      {
        name: network_interface_name
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '${virtualNetwork.id}/subnets/${subnet_name}'
          }
          publicIPAddress: {
            id: publicIPAddress.id
        }
      }
    }
    ]
  }
}

resource windowsVM 'Microsoft.Compute/virtualMachines@2020-12-01' = {
  name: virtual_machine_name
  location: location_name
  properties: {
    hardwareProfile: {
      vmSize: virtual_machine_size
    }
    osProfile: {
      computerName: virtual_machine_name
      adminUsername: adminuser
      adminPassword: adminpassword
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: '2019-Datacenter'
        version: 'latest'
      }
      osDisk: {
        name: '${virtual_machine_name}-osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: networkInterface.id
        }
      ]
    }
  }
}




