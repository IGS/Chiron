#!/bin/bash
set -euo pipefail

IMAGE_VERSION='1.0.0'

docker rmi -f chiron-bracken:latest chiron-bracken:${IMAGE_VERSION}
docker build --no-cache --platform linux/amd64 -t chiron-bracken:latest -t chiron-bracken:${IMAGE_VERSION} .
docker images

echo "If ready for release, run: "
echo "  docker push libbyreeves/chiron-bracken"
echo "  docker push libbyreeves/chiron-bracken:${IMAGE_VERSION}"
