#!/bin/bash
# Builds the Docker image and pushes it to Docker Hub.
#
# The version and the tags come from the first line of debian/changelog, so this script is the same on every branch:
#
#   groupoffice-mailserver (26.1.2) testing;      pushes testing and 26.1.2
#   groupoffice-mailserver (26.1.3) twentysixone; pushes latest, 26.1 and 26.1.3
#
# For a local test image:
# DOCKER_BUILDKIT=0 && docker buildx build --load . -t intermesh/groupoffice-mailserver:testing
# DOCKER_BUILDKIT=0 && docker compose build mailserver
set -e

cd "$(dirname "${BASH_SOURCE[0]}")"

IMAGE="intermesh/groupoffice-mailserver"
LINE="$(head -n 1 debian/changelog)"
REGEX='^groupoffice-mailserver \(([0-9]+\.[0-9]+)\.([0-9]+)\) ([a-z]+);'

if [[ ! $LINE =~ $REGEX ]]; then
  echo "Can't read the version and distribution from debian/changelog: $LINE" >&2
  exit 1
fi

MAJOR_VERSION="${BASH_REMATCH[1]}"
VERSION="$MAJOR_VERSION.${BASH_REMATCH[2]}"
DISTRO="${BASH_REMATCH[3]}"

if [[ "$DISTRO" == "testing" ]]; then
  TAGS=(-t "$IMAGE:testing" -t "$IMAGE:$VERSION")
else
  TAGS=(-t "$IMAGE:latest" -t "$IMAGE:$MAJOR_VERSION" -t "$IMAGE:$VERSION")
fi

echo "Pushing $VERSION for $DISTRO: ${TAGS[*]}"

docker login
docker buildx build --push --platform linux/amd64,linux/arm64 "${TAGS[@]}" .
