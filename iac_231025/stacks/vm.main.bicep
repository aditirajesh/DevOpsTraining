param hub_vmname string
param spoke1_vmname string 
param spoke2_vmname string
param hubsubnetid string 
param spoke1subnetid string 
param spoke2subnetid string

@secure()
param adminPassword string 


module hub '../modules/vm_template.bicep' = {
  name: 'vm-hub'
  params: {
    subnetId: hubsubnetid
    vmname: hub_vmname
    enableIpForwarding: true
    enablePublicIp: true
    adminPassword: adminPassword
  }
}

module spoke1 '../modules/vm_template.bicep' = {
  name: 'vm-spoke1'
  params: {
    subnetId: spoke1subnetid
    vmname: spoke1_vmname
    adminPassword: adminPassword
  }
}

module spoke2 '../modules/vm_template.bicep' = {
  name: 'vm-spoke2'
  params: {
    subnetId: spoke2subnetid
    vmname: spoke2_vmname
    adminPassword: adminPassword
  }
}

output hubPrivateIp string = hub.outputs.privateIp

