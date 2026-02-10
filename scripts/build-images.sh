#!/usr/bin/env bash
set -euo pipefail

#Configure Docker to Build Inside Minikube
#This is important so you don’t push images to Docker Hub.
eval $(minikube docker-env)
#Verify:
docker ps
#If it works → your Docker is now pointing to Minikube’s daemon.

# Build images
docker build -t items-service:local ./items-service
docker build -t audit-service:local ./audit-service
