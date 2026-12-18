#!/bin/bash -e
#
# Build alpine base images for OCHA.

BASE=3.25
VERSION=3.25
EXTRAVERSION=-202612-01

REGISTRY=public.ecr.aws/unocha

# Is there a version?
if [ -z "${VERSION}" ]; then
  echo "The scripts require a non-empty version string."
  exit 1
fi

# Is there an extra version?
if [ -z "${EXTRAVERSION}" ]; then
  echo "The scripts require a non-empty extraversion string."
  exit 1
fi

# Login, so we can pull and push.
aws ecr-public get-login-password --region us-east-1 | docker login --username AWS --password-stdin public.ecr.aws/unocha

# First off, we build the customised base image.
pushd alpine-base && \
  make VERSION=${VERSION} EXTRAVERSION=${EXTRAVERSION} UPSTREAM=${BASE} buildx && \
  make VERSION=${VERSION} EXTRAVERSION=${EXTRAVERSION} MANIFEST_VERSION=${VERSION} tagx && \
  popd

# Build the s6-init base image.
pushd alpine-base-s6 && \
  make VERSION=${VERSION} EXTRAVERSION=${EXTRAVERSION} UPSTREAM=${VERSION}${EXTRAVERSION} buildx && \
  make VERSION=${VERSION} EXTRAVERSION=${EXTRAVERSION} MANIFEST_VERSION=${VERSION} tagx && \
  popd

# Login, so we can push.
# aws ecr-public get-login-password --region us-east-1 | docker login --username AWS --password-stdin public.ecr.aws/unocha
