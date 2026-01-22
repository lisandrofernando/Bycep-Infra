#!/usr/bin/env bash
set -euo pipefail

# Usage: ADMIN_PW='S3cure!' ./deploy.sh <rg-name> <rg-location>
RG_NAME=${1:-myResourceGroup}
RG_LOCATION=${2:-eastus}
BICEP_FILE="/Users/lisandrodossantossilvafernando/Desktop/Bicep/labBicep/main.bicep"
PARAMS_FILE="/Users/lisandrodossantossilvafernando/Desktop/Bicep/labBicep/main.bicepparam"

if [ -z "${ADMIN_PW:-}" ]; then
  echo "ERROR: set ADMIN_PW environment variable with the admin password."
  exit 1
fi

echo "Logging in (if required)..."
if ! az account show >/dev/null 2>&1; then
  az login
fi

echo "Creating resource group: $RG_NAME ($RG_LOCATION)"
az group create --name "$RG_NAME" --location "$RG_LOCATION" >/dev/null

echo "Validating template (WhatIf)..."
az deployment group validate \
  --resource-group "$RG_NAME" \
  --template-file "$BICEP_FILE" \
  --parameters @"$PARAMS_FILE" \
  --parameters adminPassword="$ADMIN_PW" \
  --query "properties"

echo "Starting deployment..."
az deployment group create \
  --resource-group "$RG_NAME" \
  --template-file "$BICEP_FILE" \
  --parameters @"$PARAMS_FILE" \
  --parameters adminPassword="$ADMIN_PW" \
  --no-prompt

echo "Deployment finished."