param udr_name string 
param location string = 'eastus'
param route_name string
param udr_destination_cidr string 
param nexthop string 
param vnetName string 
param subnetPrefix string

resource udr 'Microsoft.Network/routeTables@2023-11-01' = {
  name: udr_name
  location: location
  properties: {
    routes: [
      {
        name: route_name
        properties: {
          addressPrefix: udr_destination_cidr
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: nexthop
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing= {
  name: vnetName
}

resource association 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  name: '${vnetName}-subnet'
  parent: vnet
  properties: {
    addressPrefix: subnetPrefix
    routeTable: {
      id: udr.id
    }
  }
}

