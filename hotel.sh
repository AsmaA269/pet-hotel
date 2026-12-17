#!/bin/bash

set -euo pipefail

# Owner name (my name)
NAME=asma
# Makes the storage room's name unique
LUCKY=3467
# The region where we will create Azure resources
LOC=uaenorth
# Variable for a Resource Group
RG=rg-floor-$NAME
# Variable for a Storage Account
ST=storeroom$NAME$LUCKY
# Get a Azure domain
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
# Temporary password
read -s -p "Temporary password for new staff: " PW; echo



# Get resource scopes (floor)
FLOOR=$(az group show -n "$RG" --query id -o tsv)
# Get Storage Account (storage room)
STOREROOM=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)
# Get Blob Container (fridge)
FRIDGE="$STOREROOM/blobServices/default/containers/fridge"

# Create Visitor staff (Sara)
az ad user create --display-name "Sara Visitor" --user-principal-name sara@$DOMAIN --password "$PW" --force-change-password-next-sign-in true -o table
# Visitor Role - Reader on the floor
az role assignment create --assignee sara@$DOMAIN --role Reader --scope $FLOOR -o table

# Create Pet Sitter staff (Aya)
az ad user create --display-name "Aya Sitter" --user-principal-name aya@$DOMAIN --password "$PW" --force-change-password-next-sign-in true -o table
# Pet Sitter Role- 1)Reader on the storage room(Reader on the storage room)  2)add or remove food in the fridge(Blob Data Contributor on the fridge)
az role assignment create --assignee aya@$DOMAIN --role Reader --scope $STOREROOM -o table
az role assignment create --assignee aya@$DOMAIN --role "Storage Blob Data Contributor" --scope $FRIDGE -o table

# Create Accountant staff (Ali)
az ad user create --display-name "Ali Accountant" --user-principal-name ali@$DOMAIN --password "$PW"  --force-change-password-next-sign-in true -o table
# Accountant Role: Reader on the floor (Resource Group)
az role assignment create --assignee ali@$DOMAIN --role "Cost Management Reader" --scope $FLOOR -o table


# Create Delivery helper staff (Sami)
az ad user create --display-name "Sami Delivery" --user-principal-name sami@$DOMAIN --password "$PW" --force-change-password-next-sign-in true -o table
 #Delivery helper Role : put food in the fridge only
az role assignment create --assignee sami@$DOMAIN --role "Storage Blob Data Contributor" --scope "$FRIDGE" -o table

# Night guard: walks around at night and checks everything is in place
az ad user create --display-name "Nora Nightguard" --user-principal-name nora@$DOMAIN \
  --password "$PW" --force-change-password-next-sign-in true -o table
az role assignment create --assignee nora@$DOMAIN --role Reader --scope $FLOOR -o table
