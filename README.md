# Enterprise DevSecOps Cloud Platform on AWS

A furniture e-commerce application (Next.js and Medusa) with a security-checked Jenkins pipeline, deployed on AWS.

## What is implemented
- Jenkins CI pipeline that fails on security gate findings
- Secret scanning (Gitleaks) and vulnerability and Terraform scanning (Trivy, Yarn audit)
- AWS networking and an EC2 server created with Terraform
- Deployment with Docker Compose: storefront, backend, PostgreSQL, Redis, object storage
- Monitoring with Prometheus, Loki and Grafana

## Deployment
Deployment to AWS is currently manual. The demo uses HTTP and is restricted to the administrator's IP.

## Planned improvements
Automated deployment, HTTPS and monitoring alerts.