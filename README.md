# Prometheus Monitoring Stack

A comprehensive Docker-based monitoring and observability infrastructure with three deployment tiers for different use cases.

## Project Structure

```
prometheus/
├── docker-compose.yml          # Basic standalone setup
├── prometheus.yml              # Prometheus scrape configuration
├── prometheus-rules.yml        # Alert rules
├── alertmanager.yml            # Alert routing configuration
│
├── internal-machines/          # Enterprise internal monitoring
│   ├── docker-compose.yml
│   ├── prometheus.yml
│   ├── prometheus-rules.yml
│   ├── alertmanager.yml
│   ├── blackbox.yml            # HTTP endpoint probes
│   ├── node-exporter/
│   └── scripts/                # Custom metric scripts
│
└── thanos-sample/              # Distributed multi-cluster setup
    ├── docker-compose.yaml
    ├── prometheus/             # 4 Prometheus instance configs
    ├── thanos/                 # Thanos bucket & rules config
    ├── alertmanager/
    └── grafana/
```

## Deployment Tiers

### 1. Basic Setup (Root)

Simple standalone monitoring for single-server deployments.

**Services:**
- Prometheus (port 9090)
- AlertManager (port 9093)
- Node Exporter (port 9100)
- Grafana (port 3000)

**Start:**
```bash
docker-compose up -d
```

**Access:**
- Prometheus: http://localhost:9090
- Grafana: http://localhost:3000 (admin/admin)
- AlertManager: http://localhost:9093

---

### 2. Internal Machines Setup

Enterprise monitoring for internal infrastructure with external endpoint health checks.

**Services:**
- Prometheus, Grafana, AlertManager
- Blackbox Exporter (HTTP/HTTPS probes)
- Script Exporter (custom metrics)

**Monitored Targets:**
- 4 internal VMs (Jenkins master/slaves)
- External URLs via Blackbox (skynewsarabia.com, google.com, etc.)

**Start:**
```bash
cd internal-machines
docker-compose up -d
```

**Features:**
- Email alerts via SMTP
- Custom memory metrics via shell scripts
- HTTP/HTTPS endpoint monitoring

---

### 3. Thanos Multi-Cluster Setup

Advanced distributed monitoring with long-term storage and cross-cluster querying.

**Architecture:**
```
4x Prometheus → Thanos Sidecars → MinIO (S3)
                      ↓
              Thanos Querier ← Query Frontend
                      ↓
              Thanos Ruler → AlertManager
```

**Services:**
- 4 Prometheus instances (ports 9081-9084)
- Thanos Querier (port 10902)
- Thanos Query Frontend (port 10901)
- Thanos Store Gateway
- Thanos Compactor
- Thanos Ruler (port 10903)
- MinIO S3 storage (ports 9000/9001)
- AlertManager, Grafana

**Start:**
```bash
cd thanos-sample
docker-compose up -d
```

**Access:**
- Thanos Query: http://localhost:10902
- MinIO Console: http://localhost:9001 (smth/Need8Chars)
- Grafana: http://localhost:3000

## Alert Rules

| Rule | Condition | Severity |
|------|-----------|----------|
| InstanceDown | Target unreachable > 1 min | Critical |
| MemoryUsage | Free memory < 30% | Warning |
| CPUUsage | CPU usage > 80% | Warning |

## Configuration

### Adding Scrape Targets

Edit `prometheus.yml`:

```yaml
scrape_configs:
  - job_name: 'my-service'
    static_configs:
      - targets: ['host:port']
```

### Adding Alert Rules

Edit `prometheus-rules.yml`:

```yaml
groups:
  - name: my-alerts
    rules:
      - alert: MyAlert
        expr: up == 0
        for: 1m
        labels:
          severity: critical
```

### Blackbox HTTP Probes

Edit `internal-machines/blackbox.yml` to add endpoint monitoring:

```yaml
modules:
  http_2xx:
    prober: http
    http:
      valid_http_versions: ["HTTP/1.1", "HTTP/2.0"]
      valid_status_codes: [200]
```

## Requirements

- Docker & Docker Compose
- Ports: 3000, 9090, 9093, 9100, 9115 (varies by setup)

## Technologies

- **Prometheus** v2.50.1 - Time-series database
- **Thanos** v0.31.0 - Distributed Prometheus
- **Grafana** Enterprise - Visualization
- **AlertManager** - Alert routing
- **MinIO** - S3-compatible storage
- **Node Exporter** - System metrics
- **Blackbox Exporter** - Endpoint probing
- **Script Exporter** v2.18.0 - Custom metrics
