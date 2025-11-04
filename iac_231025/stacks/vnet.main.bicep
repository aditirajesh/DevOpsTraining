param hubName string
param spoke1Name string 
param spoke2Name string
param hubsubnetcidr string 
param spoke1subnetcidr string 
param spoke2subnetcidr string
param hubcidr string
param spoke1cidr string 
param spoke2cidr string

module vnet_hub '../modules/vnet_template.bicep' = {
  name:'vnet-hub'
  params: {
    name: hubName
    addressPrefixSubnet: hubsubnetcidr
    addressPrefixVn: hubcidr
  }
}

module vnet_spoke1 '../modules/vnet_template.bicep' = { 
  name:'vnet-spoke1'
  params: {
    name: spoke1Name
    addressPrefixSubnet: spoke1subnetcidr
    addressPrefixVn: spoke1cidr
  }
}

module vnet_spoke2 '../modules/vnet_template.bicep' = {
  name: 'vnet-spoke2'
  params: {
    name: spoke2Name
    addressPrefixSubnet: spoke2subnetcidr
    addressPrefixVn: spoke2cidr
  }
}


output hubVnetId string = vnet_hub.outputs.vnetId
output spoke1VnetId string = vnet_spoke1.outputs.vnetId
output spoke2VnetId string = vnet_spoke2.outputs.vnetId
output hubSubnetId string = vnet_hub.outputs.subnetId
output spoke1SubnetId string = vnet_spoke1.outputs.subnetId
output spoke2SubnetId string = vnet_spoke2.outputs.subnetId
output spoke1SubnetPrefix string = vnet_spoke1.outputs.subnetPrefix
output spoke2SubnetPrefix string = vnet_spoke2.outputs.subnetPrefix
