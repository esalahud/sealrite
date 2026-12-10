# SealRite

**Ship it sealed. Prove it anytime.**

SealRite is a release-seal service: submit a build artifact's digest and get back a verifiable record of what shipped, when, and with which evidence (scan results, SBOM, signature). The platform that runs it is held to the same standard: every infrastructure and application change is planned, scanned, signed and verified before it reaches production, and the evidence is produced automatically.

## Why it exists

Security and compliance claims are only as good as the evidence behind them. Too often that evidence is assembled by hand, after the fact. SealRite explores the opposite: a platform where verifiability is built in, so "is this what we shipped, and was it checked?" has an automated, provable answer for both the product and the platform underneath it.

## What's inside

| Layer | Approach |
|---|---|
| Infrastructure | Terraform: VPC, Amazon EKS, ECR, remote state with locking; reproducible build-up and teardown |
| Workloads | Kubernetes, deployed with a purpose-built Helm chart; separate staging and production |
| Delivery | GitHub Actions with OIDC (no stored cloud keys); IaC and image scanning, SBOM, image signing, gated promotion |
| Protection | Admission policies (signed images only, no privileged pods), network policies, runtime threat detection |
| Observability | Metrics and dashboards for the service and the cluster |

## Status

| Milestone | State |
|---|---|
| Foundations and release gate | Done (v0.0) |
| Infrastructure (Terraform + EKS) | Planned |
| Service + Helm | Planned |
| Secure delivery pipeline | Planned |
| Workload protection and monitoring | Planned |

Architecture decisions are recorded in [`docs/adr/`](docs/adr/).

## Author
GitHub profile: [Esa Salahuddin](https://github.com/esalahud)

© 2026 Esa Salahuddin. All rights reserved. This repository is published for review only; no part of it may be used, modified or distributed without the author's prior written consent.
