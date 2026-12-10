# SealRite Threat Model

- **Version:** 0 (release v0.0)
- **Method:** data-flow diagram with trust boundaries, threats classified with STRIDE
- **Updated:** with every release; each threat maps to a control and to the automated evidence that the control works

## Scope

Version 0 covers the path from the developer's workstation to the public repository. Later releases add the cloud account, the Kubernetes cluster, the delivery pipeline and the running service.

## Data flow

```mermaid
flowchart LR
  subgraph WS["Developer workstation (trust boundary)"]
    Dev["Developer"] --> Local["Local Git repository"]
    Hooks["Pre-commit hooks and release gate"]
    Local --- Hooks
  end
  subgraph GH["GitHub (trust boundary)"]
    Staging[("Private staging repository")]
    Public[("Public repository")]
    Scan["Secret scanning and push protection"]
  end
  Local -->|"git push (gated)"| Staging
  Staging -->|"make publish (gated, typed confirmation)"| Public
  Scan -.-> Staging
  Scan -.-> Public
```

## Threats

| ID | STRIDE | Threat | Control | Evidence | Status |
|---|---|---|---|---|---|
| T-01 | Information disclosure | A secret is committed and pushed | gitleaks at commit and at push; GitHub push protection | Gate test with a planted fake key is blocked | Mitigated |
| T-02 | Information disclosure | Non-public material is published | Term denylist in the release gate; typed confirmation in `make publish` | Gate test with a blocked term is blocked | Mitigated |
| T-03 | Information disclosure | A personal email address appears in public history | Gate accepts only GitHub noreply identities; GitHub blocks pushes that expose a private email | Gate test with a non-noreply identity is blocked | Mitigated |
| T-04 | Tampering | Local hooks are skipped with `--no-verify` | GitHub push protection now; CI re-check of the gate (planned) | Bypass demonstrated in testing | Open: closes when the CI re-check is added |
| T-05 | Elevation of privilege | In the cloud project, workloads can reach other resources in the same project by default | Per-workload IAM roles with least privilege (planned) | Assessment planned with the infrastructure release | Open: assessed with the infrastructure release |

## Open risks

Open risks stay listed until a control exists and automated evidence shows that it works. A risk is never removed only because it has not been exploited.
