param location string = resourceGroup().location
param subnetId string
param adminUsername string = 'fatihadmin'
@secure()
param adminPassword string

// Public IP
resource publicIp 'Microsoft.Network/publicIPAddresses@2023-11-01' = {
  name: 'dual-cloud-pip'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

// Network Interface (NIC)
resource nic 'Microsoft.Network/networkInterfaces@2023-11-01' = {
  name: 'dual-cloud-nic'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: publicIp.id
          }
          subnet: {
            id: subnetId
          }
        }
      }
    ]
  }
}

// Virtual Machine (Ubuntu 22.04)
resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: 'dual-cloud-vm'
  location: location
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s_v2' // Free Tier uyumlu
    }
    osProfile: {
      computerName: 'dualcloudvm'
      adminUsername: adminUsername
      adminPassword: adminPassword
      customData: base64('#!/bin/bash\napt-get update -y\napt-get install -y apache2\nsystemctl start apache2\nsystemctl enable apache2\necho "<h1>Merhaba! Dual-Cloud Projesi Azure Uzerinde Calisiyor!</h1>" > /var/www/html/index.html')
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
        }
      ]
    }
  }
}

output publicIpAddressId string = publicIp.id
