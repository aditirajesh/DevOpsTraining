param hubName string
param hubCidr string 
param hubSubnetCidr string
param spoke1Name string 
param spoke1Cidr string 
param spoke1SubnetCidr string 
param spoke2Name string 
param spoke2Cidr string 
param spoke2SubnetCidr string

param hubVMName string
param spoke1VMName string
param spoke2VMName string

@secure()
param adminPassword string 

param udr1Name string 
param udr2Name string




module vnets '../stacks/vnet.main.bicep' = {
  name: 'stack-vnets'
  params: {
    hubName: hubName
    hubcidr: hubCidr
    hubsubnetcidr: hubSubnetCidr
    spoke1Name: spoke1Name
    spoke1cidr: spoke1Cidr
    spoke1subnetcidr: spoke1SubnetCidr
    spoke2Name: spoke2Name
    spoke2cidr: spoke2Cidr
    spoke2subnetcidr: spoke2SubnetCidr
  }
}

module vms '../stacks/vm.main.bicep' = {
  name: 'stack-vms'
  params: {
    hub_vmname: hubVMName
    hubsubnetid: '${vnets.outputs.hubVnetId}/subnets/${hubName}-subnet'
    spoke1_vmname: spoke1VMName
    spoke1subnetid: '${vnets.outputs.spoke1VnetId}/subnets/${spoke1Name}-subnet'
    spoke2_vmname: spoke2VMName
    spoke2subnetid: '${vnets.outputs.spoke2VnetId}/subnets/${spoke2Name}-subnet'
    adminPassword: adminPassword
  }
}

module routes '../stacks/routes.main.bicep' = {
  name: 'stack-routes'
  params: {
    hubVnetId: vnets.outputs.hubVnetId
    hubvmcidr: vms.outputs.hubPrivateIp
    hubvnetname: hubName
    spoke1VnetId: vnets.outputs.spoke1VnetId
    spoke1cidr: spoke1Cidr
    spoke1vnetname: spoke1Name
    spoke1subnetcidr: spoke1SubnetCidr
    spoke2VnetId: vnets.outputs.spoke2VnetId
    spoke2cidr: spoke2Cidr
    spoke2vnetname: spoke2Name
    spoke2subnetcidr: spoke2SubnetCidr
    udr1_name: udr1Name
    udr2_name: udr2Name
  }
}
