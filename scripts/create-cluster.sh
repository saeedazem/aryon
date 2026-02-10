#!/usr/bin/env bash
set -euo pipefail

#Install Minikube (Linux)
#Verify:
#minikube version
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

#Start Minikube Cluster 
minikube start \
  --driver=docker \
  --cpus=4 \
  --memory=6g \
  --disk-size=20g \
  --kubernetes-version=stable
# kubectl cluster-info --context kind-aryon
#Verify:
kubectl get nodes
#Enable Required Addons
minikube addons enable ingress
minikube addons enable metrics-server

