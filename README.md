# HelloPage

A 1-page website in one nginx container, used to practise DevOps step by step:
Git, Docker, ACR, Terraform, Azure Pipelines, Kubernetes (AKS) and ArgoCD.

```
GitHub -> Azure Pipelines (scan, build, push) -> ACR -> tag in k8s/ -> ArgoCD -> AKS -> public IP
```

## Folders

| Folder / file | What it is |
| --- | --- |
| `site/` | The web page, nginx settings and Dockerfile |
| `infra/terraform/` | Azure: resource group, ACR, AKS |
| `azure-pipelines.yml` | The pipeline: scan, build, release |
| `k8s/` | Kubernetes: Deployment, Service, Kustomization |
| `argocd/` | Tells ArgoCD what to deploy |

## Run it on your laptop

```bash
docker build -t hellopage:local site
docker run -d --name hellopage -p 8080:8080 hellopage:local
```

Open http://localhost:8080. Stop it with `docker rm -f hellopage`.

## Cost warning

AKS costs money every hour. Delete everything when you finish:

```bash
cd infra/terraform
terraform destroy
```
