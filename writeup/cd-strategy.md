---

## 6) CD Strategy write-up

### `writeup/cd-strategy.md`
```md
# Continuous Delivery Strategy

## Goals / Evaluation Criteria
- Safe rollouts: progressive delivery (canary/blue-green), fast rollback
- Supply chain security: signed images, SBOM, policy enforcement
- Repeatability: single source of truth for cluster + apps (GitOps)
- Observability: metrics/logs/traces; SLO-based alerting

## Recommended Approach (GitOps)
**Argo CD** or **FluxCD**:
- App manifests (Helm/Kustomize) stored in Git
- Cluster continuously reconciles to Git state
- Clear audit trail of changes and rollbacks

Why:
- Works cleanly with Kubernetes-native workflows
- Easy multi-env promotions (dev -> staging -> prod)
- Drift detection + auto-remediation

## Build & Release (CI)
Use:
- GitHub Actions / GitLab CI / Jenkins (vendor depends on org)
Pipeline steps:
1. Lint + unit tests
2. Build images
3. Scan (Trivy/Snyk) + SBOM (Syft)
4. Sign images (cosign)
5. Push to registry (ECR/GCR/ACR/DockerHub)
6. Update Helm chart values (image tag) in GitOps repo via PR
7. Argo CD sync to deploy

## Progressive delivery
- Argo Rollouts or Flagger for canary
- Use metrics-based analysis (Prometheus) to auto-promote/rollback

## Secrets
- External Secrets Operator with a cloud secret manager (AWS Secrets Manager / GCP Secret Manager / Vault)

## Tool selection summary
- GitOps: Argo CD (rich UI, strong ecosystem) or Flux (lightweight)
- CI: org-standard (GitHub Actions is easiest for OSS)
- Image scanning: Trivy (simple) / Snyk (managed)
- Policy: Kyverno or OPA Gatekeeper