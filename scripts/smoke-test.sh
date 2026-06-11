#!/bin/bash
set -e
#Application url 
APPLICATION_URL=${APPLICATION_URL:-"http://nodejs-api/health"}
echo "Starting smoke test..."
for i in {1..5}
do
    echo "Attempt ${i}"
    if curl -f ${APPLICATION_URL}
    then
        echo "Smoke test successful"
        exit 0
    fi
    echo "Waiting for application..."
    sleep 10
done
echo "Smoke test failed"
exit 1
