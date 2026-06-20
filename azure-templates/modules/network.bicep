param location string = resourceGroup().location

// Ağ Güvenlik Grubu (NSG) - 80 Portu Açık
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: 'dual-cloud-nsg'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-HTTP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// Sanal Ağ (VNet) ve Subnet
resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'dual-cloud-vnet'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.4.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'public-subnet'
        properties: {
          addressPrefix: '10.4.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

output subnetId string = vnet.properties.subnets[0].id
