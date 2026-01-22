param locationA string 
param locationB string 

param vnetAName string = 'VNET-01'
param vnetBName string = 'VNET-02'

param subnetAName string = 'Snet-01'
param subnetBName string = 'Snet-02'

param vnetAAddressPrefix string = '10.0.0.0/24'
param vnetBAddressPrefix string = '10.0.1.0/24'
param subnetAAddressPrefix string = '10.0.0.0/24'
param subnetBAddressPrefix string = '10.0.1.0/24'



param vmAName string = 'vm-eastus'
param vmBName string = 'vm-westeurope'
param vmSize string = 'Standard_D2s_v3'

param adminUsername string
@secure()
param adminPassword string

var imageRef = {
  publisher: 'Canonical'
  offer: '0001-com-ubuntu-server-focal'
  sku: '20_04-lts-gen2'
  version: 'latest'
}
// VNET A (East US)
resource vnetA 'Microsoft.Network/virtualNetworks@2022-09-01' = {
  name: vnetAName
  location: locationA
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAAddressPrefix
      ]
    }
    subnets: [
      {
        name: subnetAName
        properties: {
          addressPrefix: subnetAAddressPrefix
        }
      }
    ]
  }
}

// VNET B (West Europe)
resource vnetB 'Microsoft.Network/virtualNetworks@2022-09-01' = {
  name: vnetBName
  location: locationB
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetBAddressPrefix
      ]
    }
    subnets: [
      {
        name: subnetBName
        properties: {
          addressPrefix: subnetBAddressPrefix
        }
      }
    ]
  }
}

// Peering A -> B
resource peeringAtoB 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2022-09-01' = {
  name: '${vnetA.name}/peering-to-${vnetB.name}'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetB.id
    }
  }
  dependsOn: [
    vnetA
    vnetB
  ]
}

// Peering B -> A
resource peeringBtoA 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2022-09-01' = {
  name: '${vnetB.name}/peering-to-${vnetA.name}'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetA.id
    }
  }
  dependsOn: [
    vnetA
    vnetB
  ]
}

// Network Security Group A
resource nsgA 'Microsoft.Network/networkSecurityGroups@2022-09-01' = {
  name: '${vnetA.name}-nsg'
  location: locationA
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH'
        properties: {
          priority: 1000
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '22'
        }
      }
    ]
  }
}

// Network Security Group B
resource nsgB 'Microsoft.Network/networkSecurityGroups@2022-09-01' = {
  name: '${vnetB.name}-nsg'
  location: locationB
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH'
        properties: {
          priority: 1000
          protocol: 'Tcp'
          access: 'Allow'
          direction: 'Inbound'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '22'
        }
      }
    ]
  }
}

// Public IP for VM A
resource pipA 'Microsoft.Network/publicIPAddresses@2022-09-01' = {
  name: '${vmAName}-pip'
  location: locationA
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

// NIC A
resource nicA 'Microsoft.Network/networkInterfaces@2022-09-01' = {
  name: '${vmAName}-nic'
  location: locationA
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnetA.name, subnetAName)
          }
          publicIPAddress: {
            id: pipA.id
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgA.id
    }
  }
  dependsOn: [
    vnetA
    pipA
    nsgA
  ]
}

// NIC B (no public IP)
resource nicB 'Microsoft.Network/networkInterfaces@2022-09-01' = {
  name: '${vmBName}-nic'
  location: locationB
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnetB.name, subnetBName)
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgB.id
    }
  }
  dependsOn: [
    vnetB
    nsgB
  ]
}

// Virtual Machine A (East US)
resource vmA 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmAName
  location: locationA
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmAName
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
      }
    }
    storageProfile: {
      imageReference: imageRef
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nicA.id
        }
      ]
    }
  }
  dependsOn: [
    nicA
  ]
}

// Virtual Machine B (West Europe)
resource vmB 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmBName
  location: locationB
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmBName
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
      }
    }
    storageProfile: {
      imageReference: imageRef
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nicB.id
        }
      ]
    }
  }
  dependsOn: [
    nicB
  ]
}
