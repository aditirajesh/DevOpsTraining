param name string 
param location string = 'eastus'
param addressPrefixVn string 
param addressPrefixSubnet string



resource virtualNetwork 'Microsoft.Network/virtualNetworks@2019-11-01' = {
  name: name
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressPrefixVn
      ]
    }
    subnets: [
      {
        name: '${name}-subnet'
        properties: {
          addressPrefix: addressPrefixSubnet
        }
      }
    ]
  }
}



output vnetId string = virtualNetwork.id
output vnetName string = virtualNetwork.name
output subnetId string = virtualNetwork.properties.subnets[0].id
output subnetPrefix string = addressPrefixSubnet
