#!/bin/bash
set -e
NAMESPACE="production"
echo "Checking deployment rollout..."
kubectl rollout status deployment/nodejs-api -n ${NAMESPACE}
echo "Checking pod status..."
kubectl get pods -n ${NAMESPACE}
FAILED_PODS=$(kubectl get pods -n ${NAMESPACE} | grep -E "CrashLoopBackOff|Error" || true)

if [ ! -z "$FAILED_PODS" ]
then
    echo "Unhealthy pods detected"

    echo "$FAILED_PODS"

    exit 1
fi

echo "Health check successful"
