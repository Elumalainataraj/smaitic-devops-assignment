#!/bin/bash
set -e
APP_NAME="nodejs-api"
NAMESPACE="production"
STORAGE_ACCOUNT="smaiticstorage"
CONTAINER_NAME="deployment-backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
mkdir -p backups
echo "Checking deployment existence..."

if kubectl get deployment ${APP_NAME} -n ${NAMESPACE} > /dev/null 2>&1
then
    echo "Taking deployment backup..."
    kubectl get deployment ${APP_NAME} -n ${NAMESPACE} -o yaml > backups/deployment-${TIMESTAMP}.yaml
    echo "Taking helm values backup..."
    helm get values ${APP_NAME} -n ${NAMESPACE} -o yaml > backups/values-${TIMESTAMP}.yaml
    echo "Uploading deployment backup..."
    az storage blob upload \
    --account-name ${STORAGE_ACCOUNT} \
    --container-name ${CONTAINER_NAME} \
    --file backups/deployment-${TIMESTAMP}.yaml \
    --name deployment-${TIMESTAMP}.yaml \
    --overwrite

    echo "Uploading helm values backup..."

    az storage blob upload \
    --account-name ${STORAGE_ACCOUNT} \
    --container-name ${CONTAINER_NAME} \
    --file backups/values-${TIMESTAMP}.yaml \
    --name values-${TIMESTAMP}.yaml \
    --overwrite

    echo "Backup completed successfully"
else
    echo "Deployment does not exist. Skipping backup."
fi
