param hubvmcidr string 
param udr1_name string 
param udr2_name string 
param spoke1cidr string
param spoke2cidr string 
param spoke1vnetname string 
param spoke2vnetname string
param hubvnetname string 
param spoke1VnetId string 
param spoke2VnetId string 
param hubVnetId string
param spoke1subnetcidr string 
param spoke2subnetcidr string 

//user defined route tables and their associations
module udr1 '../modules/routes.bicep' = {
  name: 'udr1'
  params: {
    nexthop: hubvmcidr
    route_name: 'spoke1-to-spoke2'
    subnetPrefix: spoke1subnetcidr
    udr_destination_cidr: spoke2cidr
    udr_name: udr1_name
    vnetName: spoke1vnetname
  }
}

module udr2 '../modules/routes.bicep' = {
  name: 'udr2'
  params: {
    nexthop: hubvmcidr
    route_name: 'spoke2-to-spoke1'
    subnetPrefix: spoke2subnetcidr
    udr_destination_cidr: spoke1cidr
    udr_name: udr2_name
    vnetName: spoke2vnetname
  }
}

//Peerings 
resource hubtospoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2020-07-01' = {
  name: '${hubvnetname}/hub-to-spoke1'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    remoteVirtualNetwork: {
      id: spoke1VnetId
    }
  }
}

resource spoke1tohub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2020-07-01' = {
  name: '${spoke1vnetname}/spoke1-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
}

resource hubtospoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2020-07-01' = {
  name: '${hubvnetname}/hub-to-spoke2'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    remoteVirtualNetwork: {
      id: spoke2VnetId
    }
  }
}

resource spoke2tohub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2020-07-01' = {
  name: '${spoke2vnetname}/spoke2-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
}



