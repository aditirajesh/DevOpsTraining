param vmname string 
param location string = 'eastus'
param adminUsername string = 'azureuser'

@secure()
param adminPassword string
param enablePublicIp bool = false
param enableIpForwarding bool = false
param subnetId string

resource publicIPAddress 'Microsoft.Network/publicIPAddresses@2023-11-01' = if (enablePublicIp) {
  name: '${vmname}-pip'
  location: location
  sku: { name: 'Standard' }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource networkSecurityGroup 'Microsoft.Network/networkSecurityGroups@2023-11-01' = if (enablePublicIp) {
  name: '${vmname}-nsg'
  location: location
  properties: {
    securityRules: [
      {
        name: 'AllowSSH'
        properties: {
          description: 'Allows SSH'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 100
          direction: 'Inbound'
        }
      }
    ]
  }
}

resource networkInterface 'Microsoft.Network/networkInterfaces@2023-11-01' = {
  name: '${vmname}-nic'
  location: location
  properties: {
    enableIPForwarding: enableIpForwarding
    networkSecurityGroup: enablePublicIp ? {
      id: networkSecurityGroup.id
    } : null
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: subnetId
          }
          publicIPAddress: enablePublicIp ? {
            id: publicIPAddress.id
          } : null
        }
      }
    ]
  }
}
 
resource vm 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmname
  location: location
  properties: {
    hardwareProfile: { vmSize: 'Standard_DS1_v2' } 
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts'
        version: 'latest'
      }
      osDisk: {
        name: '${vmname}-osdisk'
        createOption: 'FromImage'
        managedDisk: { storageAccountType: 'Standard_LRS' }
      }
    }
    osProfile: {
      computerName: vmname
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: { disablePasswordAuthentication: false }
    }
    networkProfile: { networkInterfaces: [ { id: networkInterface.id, properties: { primary: true } } ] }
    diagnosticsProfile: { bootDiagnostics: { enabled: true } }
  }
}

output nicId string = networkInterface.id
output privateIp string = networkInterface.properties.ipConfigurations[0].properties.privateIPAddress
output publicIpId string = enablePublicIp ? publicIPAddress.id : ''
