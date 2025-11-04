using 'orchestrator/main.bicep'

param hubCidr =  '10.0.0.0/16'

param hubName =  'aditi-vnet-hub'

param hubSubnetCidr =  '10.0.0.0/24'

param hubVMName =  'aditi-vm-hub'

param spoke1Cidr =  '10.1.0.0/16'

param spoke1Name =  'aditi-vnet-spoke1'

param spoke1SubnetCidr = '10.1.0.0/24'

param spoke1VMName =  'aditi-vm-spoke1'

param spoke2Cidr =  '10.2.0.0/16'

param spoke2Name =  'aditi-vnet-spoke2'

param spoke2SubnetCidr =  '10.2.0.0/24'

param spoke2VMName =  'aditi-vm-spoke2'

param udr1Name =  'spoke1-udr'

param udr2Name =  'spoke2-udr'

param adminPassword = 'mypassword'
