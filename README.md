# Enterpriseee


# DevOps / Platform Engineer Take-Home Assignment

## Repository Layout

```text
.
├── setup.sh            # Idempotent end-to-end setup for kind, ingress-nginx, and Helm release
├── README.md           # Documentation, resource sizing, trade-offs, and AI disclosure
├── ANSWERS.md          # Written answer for Part 5 (Gateway API migration)
├── service/            # Python HTTP service (/ and /healthz), multi-stage Dockerfile, .dockerignore
├── chart/              # Helm chart (Deployment, Service, Ingress, ConfigMap)
└── lab/                # Part 4 debugging lab (broken-chart/, FINDINGS.md, session recording)
