# Phase 2 Plan — Real Infrastructure Integration

## Objective

Replace all mock modules with real Kubernetes tooling running on **Minikube** (local) or a managed cluster (cloud). The agent logic stays identical — only the tool layer changes.

---

## Prerequisites

```bash
# Install Minikube
winget install Kubernetes.minikube

# Install kubectl
winget install Kubernetes.kubectl

# Install Helm
winget install Helm.Helm

# Install Falco (via Helm)
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm install falco falcosecurity/falco --namespace falco --create-namespace

# Install Trivy
winget install AquaSecurity.Trivy
```

---

## Module Replacement Map

### 1. `mock_cluster.py` → `real_cluster.py`

```python
import subprocess, json

def get_cluster() -> dict:
    result = subprocess.run(
        ["kubectl", "get", "pods", "--all-namespaces", "-o", "json"],
        capture_output=True, text=True
    )
    return json.loads(result.stdout)

def get_namespaces() -> list[str]:
    result = subprocess.run(
        ["kubectl", "get", "namespaces", "-o", "jsonpath={.items[*].metadata.name}"],
        capture_output=True, text=True
    )
    return result.stdout.split()
```

### 2. `mock_scanner.py` → `real_scanner.py`

```python
import subprocess, json

def run_trivy_scan(image: str) -> list[dict]:
    result = subprocess.run(
        ["trivy", "image", "--format", "json", image],
        capture_output=True, text=True
    )
    report = json.loads(result.stdout)
    return report.get("Results", [])

def run_kube_hunter() -> list[dict]:
    result = subprocess.run(
        ["kube-hunter", "--remote", "--report", "json"],
        capture_output=True, text=True
    )
    return json.loads(result.stdout).get("vulnerabilities", [])
```

### 3. `mock_kubectl.py` → `real_kubectl.py`

```python
import subprocess

def apply_network_policy(namespace: str, policy_yaml: str) -> tuple[bool, str]:
    result = subprocess.run(
        ["kubectl", "apply", "-f", "-", "-n", namespace],
        input=policy_yaml, capture_output=True, text=True
    )
    return result.returncode == 0, result.stdout or result.stderr

def rotate_secret(namespace: str, secret_name: str, new_value: str) -> tuple[bool, str]:
    result = subprocess.run(
        ["kubectl", "create", "secret", "generic", secret_name,
         f"--from-literal=value={new_value}", "-n", namespace,
         "--dry-run=client", "-o", "yaml"],
        capture_output=True, text=True
    )
    # Apply the patched secret
    apply = subprocess.run(
        ["kubectl", "apply", "-f", "-"],
        input=result.stdout, capture_output=True, text=True
    )
    return apply.returncode == 0, apply.stdout
```

### 4. Falco Alerts → Real gRPC Stream

```python
import falco  # pip install pycosim

def stream_falco_alerts():
    client = falco.Client(endpoint="localhost:5060", output_format="json")
    for event in client.get():
        yield {
            "rule": event.rule,
            "priority": event.priority,
            "message": event.output,
            "timestamp": event.time,
        }
```

---

## Migration Checklist

- [ ] Set up Minikube cluster with intentionally vulnerable workloads
- [ ] Deploy Falco with custom ruleset for attack detection
- [ ] Configure Trivy to scan running images
- [ ] Implement `real_cluster.py` with kubectl integration
- [ ] Implement `real_scanner.py` with Trivy + kube-hunter
- [ ] Implement `real_kubectl.py` with real remediation commands
- [ ] Add dry-run / approval mode before executing destructive actions
- [ ] Add audit log to disk for all kubectl operations
- [ ] Implement gRPC Falco alert consumer
- [ ] Update `config.py` with `USE_REAL_INFRA=true/false` toggle
- [ ] Update `arena_graph.py` to select real vs mock tools based on config
- [ ] Integration test: full arena run on Minikube
