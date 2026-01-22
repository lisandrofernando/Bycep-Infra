param(
  [string]$ResourceGroupName = "arm",
  [string]$Location = "eastus",
  [string]$BicepFile = "/Users/lisandrodossantossilvafernando/Desktop/Bicep/labBicep/main.bicep",
  [string]$ParamsFile = "/Users/lisandrodossantossilvafernando/Desktop/Bicep/labBicep/main.bicepparam"
)

if (-not $env:ADMIN_PW) {
  Write-Error "Set the ADMIN_PW environment variable before running the script."
  exit 1
}

# Write-Host "Connecting to Azure..."
# Connect-AzAccount | Out-Null

# Write-Host "Creating resource group $ResourceGroupName in $Location..."
New-AzResourceGroup -Name $ResourceGroupName -Location $Location -ErrorAction Stop | Out-Null

# Convert password to SecureString
$securePassword = ConvertTo-SecureString $env:ADMIN_PW -AsPlainText -Force

Write-Host "Running WhatIf (validation)..."
New-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName `
  -TemplateFile $BicepFile -TemplateParameterFile $ParamsFile `
  -adminPassword $securePassword -WhatIf -ErrorAction SilentlyContinue

Write-Host "Deploying template..."
New-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName `
  -TemplateFile $BicepFile -TemplateParameterFile $ParamsFile `
  -adminPassword $securePassword -Verbose

Write-Host "Done."