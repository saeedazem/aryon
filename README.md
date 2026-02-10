# Aryon DevOps Take-Home - Solution

## Prereqs
- Docker
- kubectl
- minikube

## Run locally with minikube

### 1) Create cluster
```bash
./scripts/create-cluster.sh
```
### 2) Build + load images into minikube
```bash
./scripts/build-images.sh
```
### 3) Deploy to Kubernetes
```bash
./scripts/deploy.sh
```
### 3) Deploy Prometheus + Grafana
```bash
./scripts/monitor.sh
```
you need to run this command from another terminal session

### Test
Create an item
```bash
curl -X POST http://localhost:8080/items \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Item","description":"Testing"}'
```

### List items
```bash
curl http://localhost:8080/items
```

### Verify audit logs in DB
```bash
kubectl -n aryon exec -it statefulset/postgres -- \
  psql -U postgres -d itemsdb -c "SELECT * FROM audit_logs ORDER BY created_at DESC LIMIT 5;"
```

### Notes
- items-service is exposed via NodePort on 8080 for easy local testing
- audit-service is ClusterIP only (internal)
- Postgres schema is initialized using /docker-entrypoint-initdb.d via ConfigMap

### CD strategy
you can find the solution in the text file writeup/cd-strategy.md

### Bonus: Monitoring (Prometheus + Grafana)
If you deploy kube-prometheus-stack (Helm), you can scrape /metrics.

### Verify Prometheus & Grafana are running
Check pods
```bash
kubectl -n monitoring get pods
```
### Test Prometheus directly
Port-forward Prometheus
```bash
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090
```
Open:
```bash
http://localhost:9090
```
you need to run this command from another terminal session

### Validate Prometheus is scraping
Go to **Status → Targets**
You should see:
- kube-state-metrics
- node-exporter
- items-service
- audit-service
If items/audit are missing → your servicemonitors.yaml is not applied or labels don’t match.

### Confirm ServiceMonitors are active
```bash
kubectl get servicemonitor -n monitoring
```
You should see something like:
```bash
items-service
audit-service
```
Check one:
```bash
kubectl describe servicemonitor items-service -n monitoring
```

### Validate metrics exist (this proves Prometheus works)
In Prometheus UI → Graph, run:
```bash
up
```

You should see 1 for:
- items-service
- audit-service

### Access Grafana:
```bash
minikube service monitoring-grafana -n monitoring
```
after running monitor.sh Open: http://localhost:3000

### Login to Grafana
Username:
```bash
admin
```
Get password:
```bash
kubectl get secret -n monitoring monitoring-grafana \
  -o jsonpath="{.data.admin-password}" | base64 --decode
```
Paste that password into Grafana.
✅ You are now logged in.

### Confirm Grafana is connected to Prometheus
In Grafana UI:
- Go to Connections → Data sources
- Open Prometheus
- Click Test
You should see:
```bash
Data source is working
```

### Test dashboards (proof everything works)
Built-in dashboards
Go to Dashboards → Browse
Open:
- Kubernetes / Compute Resources / Pod
- Kubernetes / Nodes
If graphs move → Prometheus + Grafana integration is correct.