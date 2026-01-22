param(
  [string]$ResourceGroupName = "arm",
  [string]$DeploymentName = "75e2a9b7-e73b-4ccb-bc2f-294b4fcd8a8a",
  [switch]$RemoveResourceGroup = $false,
  [switch]$Force = $false
)

<#
  Usage examples:
    # Remove latest deployment record only
    ./deletedeploy.ps1 -ResourceGroupName myRG

    # Remove specific deployment record
    ./deletedeploy.ps1 -ResourceGroupName myRG -DeploymentName "myDeploy"

    # Remove deployment record and delete the resource group (confirmation required)
    ./deletedeploy.ps1 -ResourceGroupName myRG -RemoveResourceGroup

    # Force delete RG without prompt
    ./deletedeploy.ps1 -ResourceGroupName myRG -RemoveResourceGroup -Force
#>

# Ensure Az context
if (-not (Get-AzContext -ErrorAction SilentlyContinue)) {
  Write-Host "Not signed in. Launching interactive sign-in..."
  Connect-AzAccount | Out-Null
}

# Verify resource group exists
$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
  Write-Error "Resource group '$ResourceGroupName' not found."
  exit 1
}

# Determine deployment to remove if not provided
if ([string]::IsNullOrEmpty($DeploymentName)) {
  $deployments = Get-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName -ErrorAction SilentlyContinue |
                 Sort-Object Timestamp -Descending
  if (-not $deployments) {
    Write-Host "No deployments found in resource group '$ResourceGroupName'."
  } else {
    $DeploymentName = $deployments[0].DeploymentName
    Write-Host "No DeploymentName provided. Will remove latest deployment: $DeploymentName"
  }
} else {
  Write-Host "Will remove deployment: $DeploymentName"
}

# Remove deployment record (if found)
if (-not [string]::IsNullOrEmpty($DeploymentName)) {
  try {
    Remove-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName -Name $DeploymentName -Force -ErrorAction Stop
    Write-Host "Removed deployment record: $DeploymentName"
  } catch {
    Write-Warning "Failed to remove deployment record: $($_.Exception.Message)"
  }
}

# Optionally remove entire resource group (deletes all resources)
if ($RemoveResourceGroup) {
  if (-not $Force) {
    $confirm = Read-Host "Are you sure you want to delete resource group '$ResourceGroupName' and ALL its resources? Type 'YES' to confirm"
    if ($confirm -ne 'YES') {
      Write-Host "Operation cancelled by user. Resource group preserved."
      exit 0
    }
  }

  try {
    Write-Host "Removing resource group '$ResourceGroupName'..."
    Remove-AzResourceGroup -Name $ResourceGroupName -Force -ErrorAction Stop
    Write-Host "Resource group removed."
  } catch {
    Write-Warning "Failed to remove resource group: $($_.Exception.Message)"
    exit 1
  }
} else {
  Write-Host "Resource group preserved. Use -RemoveResourceGroup to delete it."
}