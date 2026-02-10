#!/usr/bin/env bash
set -euo pipefail

kubectl apply -f k8s/base/namespace.yaml
kubectl apply -f k8s/base/db-secret.yaml
kubectl apply -f k8s/base/postgres-init-configmap.yaml
kubectl apply -f k8s/base/postgres.yaml

#Wait for Postgres:
kubectl -n aryon rollout status statefulset/postgres --timeout=120s

kubectl apply -f k8s/base/audit.yaml
kubectl apply -f k8s/base/items.yaml

kubectl -n aryon rollout status deploy/audit-service --timeout=120s
kubectl -n aryon rollout status deploy/items-service --timeout=120s

echo ""
echo "Starting port-forward for items-service on http://localhost:8080"
echo "Press CTRL+C to stop"

kubectl -n aryon port-forward svc/items-service 8080:8080

# #Expose Items Service with NodePort
# minikube service items-service -n aryon

# echo ""
# echo "Items Service is reachable at:"
# echo "  http://localhost:30080"
