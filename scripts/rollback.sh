#!/bin/bash
set -e
RELEASE="nodejs-api"
NAMESPACE="production"
echo "Getting previous Helm revision..."
PREVIOUS_REVISION=$(helm history ${RELEASE} \
-n ${NAMESPACE} \
-o json | jq '.[-2].revision')

if [ "$PREVIOUS_REVISION" == "null" ] || [ -z "$PREVIOUS_REVISION" ]
then
    echo "No previous revision found - cannot rollback"
    exit 1
fi
echo "Rolling back to revision ${PREVIOUS_REVISION}"
helm rollback ${RELEASE} ${PREVIOUS_REVISION} -n ${NAMESPACE} --wait
echo "Rollback completed successfully"
