#!/usr/bin/env bash
set -euo pipefail

#Monitoring (Prometheus + Grafana)
#If you deploy kube-prometheus-stack (Helm), you can scrape /metrics.

#Install stack - Prometheus + Grafana:
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace || true

echo "Waiting for Grafana to be Ready..."
kubectl -n monitoring rollout status deploy/monitoring-grafana --timeout=300s


#With kube-prometheus-stack, Prometheus watches for ServiceMonitor CRDs.
# servicemonitors tells Prometheus: Which service to scrape, Which namespace, Which port, Which path (/metrics), How often
# Without it: Your /metrics endpoints exist, Prometheus never calls them, Grafana dashboards stay empty
kubectl apply -f k8s/monitoring/servicemonitors.yaml

# Access Grafana
echo "Port-forwarding Grafana to http://localhost:3000"
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
