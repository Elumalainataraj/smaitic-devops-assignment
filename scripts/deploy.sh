#!/bin/bash

set -e

IMAGE_TAG=$1
RELEASE_NAME="nodejs-api"
NAMESPACE="production"

echo "Deploying image tag ${IMAGE_TAG}"

helm upgrade --install \
${RELEASE_NAME} \
helm/ \
--namespace ${NAMESPACE} \
--create-namespace \
--set image.repository=docker.io/smaitic-devops/nodejs-api \
--set image.tag=${IMAGE_TAG} \
--wait \
--timeout 300s \
--atomic

echo "Deployment completed successfully"
