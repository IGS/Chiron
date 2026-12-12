#!/bin/bash

IMAGE_VERSION='1.0.1'

docker rmi -f chiron-humann3
docker build --no-cache --platform linux/amd64 --progress=plain -t chiron-humann3:latest -t chiron-humann3:${IMAGE_VERSION} .
docker images

echo "If ready for release, run: "
echo "  docker push libbyreeves/chiron-humann3"
echo "  docker push libbyreeves/chiron-humann3:${IMAGE_VERSION}"
