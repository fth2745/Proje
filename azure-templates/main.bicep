param location string = resourceGroup().location
@secure()
param adminPassword string

module network 'modules/network.bicep' = {
  name: 'networkDeploy'
  params: {
    location: location
  }
}

module compute 'modules/compute.bicep' = {
  name: 'computeDeploy'
  params: {
    location: location
    subnetId: network.outputs.subnetId
    adminPassword: adminPassword
  }
}
