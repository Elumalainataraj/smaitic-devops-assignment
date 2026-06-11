# Career Objective

To work as a DevOps Engineer focused on building secure, scalable, and automated cloud-native infrastructure while continuously improving deployment reliability and operational efficiency.

# SMAITIC DevOps Assignment

## Overview

This repository contains a production-ready deployment design for a stateless Node.js API running on Kubernetes.

Components included:

- Secure Dockerfile
- Jenkins CI/CD Pipeline
- Helm Chart
- Kubernetes Deployment
- Kubernetes Service
- Kubernetes Ingress
- Prometheus Monitoring
- Grafana Dashboard
- ELK Logging Configuration

---

## Architecture

Developer
    ↓
 GitHub
    ↓
 Jenkins CI/CD
    ↓
 Docker Build
    ↓
 Security Scan
    ↓
 Helm Deployment
    ↓
 Kubernetes Cluster
    ↓
 Prometheus + Grafana

Application Logs
    ↓
 Filebeat
    ↓
 Logstash
    ↓
 Elasticsearch
    ↓
 Kibana

---

## Architectural Decisions

### Docker

- Multi-stage build used to reduce image size.
- Non-root user used for security.
- Node.js Alpine image used for smaller footprint.

### Kubernetes

- Deployment used for application management.
- Service used for internal communication.
- Ingress used for external access.

### Helm

- Helm chosen to simplify deployment management.
- Configuration values stored in values.yaml.

### Monitoring

- Prometheus used for metrics collection.
- Grafana used for visualization.

### Logging

- ELK Stack used for centralized log management.

---

## Assumptions

- Application listens on port 3000.
- Kubernetes ingress controller is already installed.
- Jenkins agent has Docker, Helm and kubectl available.
- Prometheus Operator is installed in the cluster.
- Container exposes health endpoints.

---

## Security Improvements

The original Dockerfile was improved with:

- Multi-stage build
- Non-root user
- Reduced image size
- Production-focused image selection
- Container resource limits
- Readiness probe
- Liveness probe

---

## Dockerfile Improvements

The provided Dockerfile was enhanced to align with production deployment practices.

### Improvements Applied

* Upgraded base image to node:20-alpine
* Implemented multi-stage build process
* Reduced final image size
* Created dedicated non-root user
* Improved container security posture
* Used npm ci for reproducible dependency installation
* Separated build and runtime environments

### Security Benefits

* Reduced attack surface
* Smaller production image
* Improved dependency consistency
* Prevention of root-level container execution
* Better suitability for Kubernetes environments

---

## CI/CD Pipeline Flow

1. Source Code Checkout
2. Application Build
3. Unit Testing
4. Docker Image Build
5. Vulnerability Scanning
6. Helm Validation
7. Kubernetes Deployment

---

## CI/CD Features

- Automated Build
- Automated Testing
- Docker Image Creation
- Vulnerability Scanning
- Deployment Automation
- Smoke Testing
- Automatic Rollback

---

## Repository Structure

├── Dockerfile
├── Jenkinsfile
├── README.md
├── helm/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── ingress.yaml
├── scripts/
│   ├── application-backup.sh
│   ├── deploy.sh
│   ├── smoke-test.sh
│   ├── health-check.sh
│   └── rollback.sh
├── monitoring/
│   ├── servicemonitor.yaml
│   └── grafana-dashboard.json
└── logging/
    ├── filebeat.yml
    └── logstash.conf

---

## Setup Instructions

### Prerequisites

* Docker installed on Jenkins agent
* Helm 3.x installed
* kubectl configured for Kubernetes cluster
* Trivy installed on Jenkins agent
* Prometheus Operator installed
* NGINX Ingress Controller installed

### Deployment Steps

1. Clone the repository

```bash
git clone <repository-url>
cd smaitic-devops-assignment
```

2. Configure Jenkins credentials

Required credentials:

* docker-credentials
* azure-storage-key

3. Review Helm configuration

Update the following values according to your environment:

* image.repository
* image.tag
* ingress.host

4. Create Kubernetes namespace

```bash
kubectl create namespace production
```

5. Execute Jenkins Pipeline

The pipeline automatically performs:

* Source Code Checkout
* Application Build
* Unit Testing
* Docker Image Build
* Vulnerability Scanning
* Artifact Upload
* Deployment Backup
* Helm Validation
* Application Deployment
* Smoke Testing
* Health Validation
* Automatic Rollback (if required)

6. Verify Deployment

```bash
kubectl get pods -n production
kubectl get svc -n production
kubectl get ingress -n production
```

7. Verify Monitoring

* Confirm ServiceMonitor discovery in Prometheus
* Import Grafana dashboard from monitoring/grafana-dashboard.json

8. Verify Logging

* Confirm Filebeat is forwarding logs
* Verify logs are searchable in Kibana


## Backup Strategy

Before deployment, the Jenkins pipeline exports the currently running Kubernetes Deployment and Helm release values.

Backups are retained for rollback and audit purposes.

In a production environment, backups would be stored in a durable object storage service such as:

- AWS S3
- Azure Blob Storage

A retention policy would be configured to keep only the latest backup versions.

## Monitoring Architecture

Application
↓
Prometheus
↓
Grafana

Metrics collected:

* CPU Usage
* Memory Usage
* Request Rate
* Response Time
* Pod Health
* Container Restarts

---

## Logging Architecture

Application Logs
↓
Filebeat
↓
Logstash
↓
Elasticsearch
↓
Kibana

Logs are centralized and searchable through Kibana.

---

## Deployment Strategy

The application is deployed using Helm.

Deployment process:

1. Backup existing deployment configuration.
2. Validate Helm chart.
3. Deploy updated application.
4. Execute smoke tests.
5. Perform health checks.
6. Complete deployment if all validations pass.

---

## Rollback Strategy

If the deployment fails, smoke tests fail, or health checks detect an unhealthy application state, the Jenkins pipeline automatically triggers a Helm rollback to the previously stable release.

Rollback process:

1. Identify previous Helm revision.
2. Execute Helm rollback.
3. Wait for deployment stabilization.
4. Verify application health.

---

## Artifact Management

Application build artifacts are packaged as compressed archives and uploaded to Azure Blob Storage.

Artifact retention supports:

* Auditability
* Recovery
* Deployment traceability
* Release management

---

## Backup Management

Before every deployment:

* Current Kubernetes Deployment is backed up.
* Current Helm values are backed up.
* Backup files are uploaded to Azure Blob Storage.

Retention policies can be configured to keep only the latest backup versions.

---

## Security Controls

The solution incorporates the following security controls:

* Multi-stage Docker build
* Non-root container execution
* Minimal Alpine base image
* Container vulnerability scanning using Trivy
* Resource requests and limits
* Kubernetes readiness probes
* Kubernetes liveness probes
* Automated deployment validation
* Automated rollback mechanism

---

## Conclusion

This solution demonstrates a production-oriented DevOps workflow using Docker, Jenkins, Helm, Kubernetes, Prometheus, Grafana, and the ELK Stack. The design focuses on security, automation, observability, deployment reliability, and operational maintainability.

