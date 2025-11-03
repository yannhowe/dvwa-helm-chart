# DVWA Helm Chart

This chart deploys [Damn Vulnerable Web Application (DVWA)](https://github.com/digininja/DVWA) together with an optional MariaDB instance. It is packaged as a standalone Helm chart so you can install DVWA into any Kubernetes cluster for training or testing security tooling.

> **Warning:** DVWA is intentionally vulnerable. **Never expose an instance deployed with this chart to the public internet or production networks.** Restrict access to isolated lab environments only.

## Prerequisites

- Kubernetes cluster v1.23+
- Helm v3
- (Optional) Existing MariaDB-compatible database if you do not want the bundled instance

## Quick Start

```bash
# Clone the chart from GitHub
git clone https://github.com/yannhowe/dvwa-helm-chart.git
cd dvwa-helm-chart

# Install into your cluster (use a dedicated namespace)
helm install dvwa . --namespace dvwa-lab --create-namespace
```

By default the deployment exposes a ClusterIP service. To reach the UI you can either create an Ingress (`values.yaml` contains an example host) or port-forward from within the same namespace:

```bash
kubectl port-forward deployment/dvwa 8080:80
open http://127.0.0.1:8080
```

## Configuration

Key settings are listed below. Consult `values.yaml` for the complete list.

| Parameter | Description | Default |
|-----------|-------------|---------|
| `image.repository` | DVWA container image | `ghcr.io/digininja/dvwa` |
| `service.type` | Kubernetes service type | `ClusterIP` |
| `ingress.enabled` | Enable ingress resource | `false` |
| `extraEnv` | Additional environment variables for the DVWA container | `[]` |
| `database.*` | Override database host/port/name/user when using an external DB | unset |
| `mariadb.enabled` | Deploy bundled MariaDB | `true` |
| `mariadb.persistence.enabled` | Use a PersistentVolumeClaim for MariaDB data | `true` |
| `mariadb.auth.*` | Database credentials (can be sourced from an existing secret) | see `values.yaml` |

When `mariadb.enabled=true`, credentials are generated from either the provided values or an existing Kubernetes secret specified by `mariadb.auth.existingSecret`. The DVWA deployment automatically wires the secret into its environment variables.

To connect DVWA to an external database instead of the bundled MariaDB:

```yaml
database:
  host: my-mariadb.default.svc.cluster.local
  port: "3306"
  name: dvwa
  user: dvwa

mariadb:
  enabled: false
```

If the external database credentials live in a separate secret, mount them into DVWA using `extraEnv`:

```yaml
extraEnv:
  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: external-db-secret
        key: password
```

## Development

Run the standard Helm validation commands before committing changes:

```bash
helm lint ./dvwa-helm-chart
helm template dvwa ./dvwa-helm-chart
```

You can also render manifests with custom values:

```bash
helm template dvwa ./dvwa-helm-chart --values my-values.yaml
```

## License

The chart is distributed under the MIT License. DVWA itself is licensed under the GNU GPL v3—review the upstream project for details.
