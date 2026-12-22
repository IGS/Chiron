#!/bin/bash

IMAGE_VERSION='1.0.0'

docker rmi -f chiron-metaphlan4
docker build --no-cache --platform linux/amd64 -t chiron-metaphlan4:latest -t chiron-metaphlan4:${IMAGE_VERSION} .
docker images

echo "If ready for release, run: "
echo "  docker push libbyreeves/chiron-metaphlan4"
echo "  docker push libbyreeves/chiron-metaphlan4:${IMAGE_VERSION}"
