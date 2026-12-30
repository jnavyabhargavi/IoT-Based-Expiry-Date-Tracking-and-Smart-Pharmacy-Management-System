# NAVYA-RFID Deployment Guide

Complete guide for deploying NAVYA-RFID to production.

## Table of Contents

1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Environment Setup](#environment-setup)
3. [Database Setup](#database-setup)
4. [Docker Deployment](#docker-deployment)
5. [Kubernetes Deployment](#kubernetes-deployment)
6. [SSL/TLS Configuration](#ssltls-configuration)
7. [Monitoring and Logging](#monitoring-and-logging)
8. [Backup and Recovery](#backup-and-recovery)
9. [Scaling](#scaling)

## Pre-Deployment Checklist

### Security
- [ ] Change all default passwords
- [ ] Generate strong SECRET_KEY
- [ ] Enable HTTPS/TLS
- [ ] Configure CORS properly
- [ ] Enable firewalls
- [ ] Set up VPN/security groups
- [ ] Review API rate limits

### Infrastructure
- [ ] Provision database server (RDS, managed DB, or self-hosted)
- [ ] Set up MQTT broker (cloud or self-hosted)
- [ ] Configure load balancer if needed
- [ ] Set up CDN for static assets
- [ ] Plan for backup strategy
- [ ] Configure monitoring and alerts

### Code
- [ ] Review and merge all PRs
- [ ] Run full test suite
- [ ] Update version numbers
- [ ] Tag release in git
- [ ] Build Docker images
- [ ] Test images locally

## Environment Setup

### Production .env File

```bash
# Backend
SECRET_KEY=your-very-secure-random-key-here-min-32-chars
DEBUG=false
ENVIRONMENT=production

# Database (Use RDS or managed database)
DATABASE_URL=postgresql://user:password@prod-db-host:5432/navya_rfid

# MQTT Broker
MQTT_BROKER=prod-mqtt-host
MQTT_PORT=8883  # Use TLS
MQTT_USERNAME=mqtt_user
MQTT_PASSWORD=secure_mqtt_password

# API Configuration
CORS_ORIGINS=https://yourdomain.com,https://www.yourdomain.com
API_BASE_URL=https://api.yourdomain.com
ACCESS_TOKEN_EXPIRE_MINUTES=30

# Frontend
REACT_APP_API_BASE_URL=https://api.yourdomain.com

# Collector
API_TOKEN=collector-bearer-token
RFID_READER_TYPE=mfrc522
```

## Database Setup

### Option 1: AWS RDS

```bash
# Create RDS instance
aws rds create-db-instance \
  --db-instance-identifier navya-rfid \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username navya_admin \
  --master-user-password 'your-secure-password' \
  --allocated-storage 100
```

### Option 2: DigitalOcean Managed Database

```bash
# Via web console or CLI:
doctl databases create \
  --engine pg \
  --region nyc1 \
  --num-nodes 1 \
  navya-rfid
```

### Option 3: Self-Hosted PostgreSQL

```bash
# Install PostgreSQL
sudo apt-get install postgresql postgresql-contrib

# Create database and user
sudo -u postgres psql << EOF
CREATE DATABASE navya_rfid;
CREATE USER navya_user WITH PASSWORD 'secure_password';
ALTER ROLE navya_user SET client_encoding TO 'utf8';
ALTER ROLE navya_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE navya_user SET default_transaction_deferrable TO on;
ALTER ROLE navya_user SET default_transaction_level TO 'read committed';
GRANT ALL PRIVILEGES ON DATABASE navya_rfid TO navya_user;
EOF

# Initialize schema
psql -U navya_user -d navya_rfid -f database/schema.sql
```

### Database Backups

```bash
# Automated daily backup
0 2 * * * pg_dump -U navya_user navya_rfid | gzip > /backups/navya-rfid-$(date +\%Y\%m\%d).sql.gz

# Restore from backup
gunzip < /backups/navya-rfid-20240115.sql.gz | psql -U navya_user -d navya_rfid
```

## Docker Deployment

### Build and Push Images

```bash
# Set registry
REGISTRY=your-registry.com
VERSION=1.0.0

# Build images
docker build -t $REGISTRY/navya-backend:$VERSION ./backend
docker build -t $REGISTRY/navya-frontend:$VERSION ./frontend
docker build -t $REGISTRY/navya-collector:$VERSION ./collector

# Push to registry
docker push $REGISTRY/navya-backend:$VERSION
docker push $REGISTRY/navya-frontend:$VERSION
docker push $REGISTRY/navya-collector:$VERSION
```

### Production docker-compose.yml

```yaml
version: '3.8'

services:
  backend:
    image: your-registry.com/navya-backend:1.0.0
    container_name: navya-backend
    environment:
      DATABASE_URL: postgresql://user:pass@db-host:5432/navya_rfid
      SECRET_KEY: ${SECRET_KEY}
      DEBUG: "false"
      MQTT_BROKER: mqtt-broker-host
    ports:
      - "8000:8000"
    restart: unless-stopped
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  frontend:
    image: your-registry.com/navya-frontend:1.0.0
    container_name: navya-frontend
    environment:
      REACT_APP_API_BASE_URL: https://api.yourdomain.com
    ports:
      - "3000:3000"
    restart: unless-stopped
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"

  collector:
    image: your-registry.com/navya-collector:1.0.0
    container_name: navya-collector
    environment:
      MQTT_BROKER: mqtt-broker-host
      API_BASE_URL: http://backend:8000
      API_TOKEN: ${API_TOKEN}
    restart: unless-stopped
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

### Deploy

```bash
# Pull latest images
docker pull your-registry.com/navya-backend:1.0.0
docker pull your-registry.com/navya-frontend:1.0.0

# Stop old containers
docker-compose down

# Start new containers
docker-compose up -d

# Verify
docker-compose ps
```

## Kubernetes Deployment

### Create Namespace

```bash
kubectl create namespace navya-rfid
```

### Create Secrets

```bash
kubectl create secret generic navya-secrets \
  --from-literal=database-url='postgresql://user:pass@db-host/navya_rfid' \
  --from-literal=secret-key='your-secret-key' \
  -n navya-rfid
```

### Deploy Backend

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: navya-backend
  namespace: navya-rfid
spec:
  replicas: 3
  selector:
    matchLabels:
      app: navya-backend
  template:
    metadata:
      labels:
        app: navya-backend
    spec:
      containers:
      - name: backend
        image: your-registry.com/navya-backend:1.0.0
        ports:
        - containerPort: 8000
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: navya-secrets
              key: database-url
        - name: SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: navya-secrets
              key: secret-key
        - name: DEBUG
          value: "false"
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health
            port: 8000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 8000
          initialDelaySeconds: 10
          periodSeconds: 5
```

## SSL/TLS Configuration

### Let's Encrypt with Nginx

```bash
# Install certbot
sudo apt-get install certbot python3-certbot-nginx

# Get certificate
sudo certbot certonly --nginx -d yourdomain.com -d api.yourdomain.com

# Auto-renewal
0 0 * * * certbot renew --quiet
```

### Nginx Configuration

```nginx
# /etc/nginx/sites-available/navya-rfid

upstream backend {
    server 127.0.0.1:8000;
}

upstream frontend {
    server 127.0.0.1:3000;
}

# Redirect HTTP to HTTPS
server {
    listen 80;
    server_name yourdomain.com api.yourdomain.com;
    return 301 https://$server_name$request_uri;
}

# HTTPS Server
server {
    listen 443 ssl http2;
    server_name api.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    client_max_body_size 10M;

    location / {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

# Frontend HTTPS
server {
    listen 443 ssl http2;
    server_name yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;

    root /var/www/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api {
        proxy_pass https://api.yourdomain.com;
    }
}
```

## Monitoring and Logging

### Prometheus Monitoring

```yaml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'navya-backend'
    static_configs:
      - targets: ['localhost:8000']
  - job_name: 'postgres'
    static_configs:
      - targets: ['localhost:9187']
```

### ELK Stack Logging

```docker
version: '3.8'

services:
  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.0.0
    environment:
      - discovery.type=single-node
    ports:
      - "9200:9200"

  kibana:
    image: docker.elastic.co/kibana/kibana:8.0.0
    ports:
      - "5601:5601"

  logstash:
    image: docker.elastic.co/logstash/logstash:8.0.0
    ports:
      - "5000:5000"
```

### Application Logging

```python
# backend/app/core/logging_config.py
import logging

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/var/log/navya-rfid/app.log'),
        logging.StreamHandler()
    ]
)
```

## Backup and Recovery

### Automated Backups

```bash
# Database backup script
#!/bin/bash
BACKUP_DIR="/backups/navya-rfid"
DATE=$(date +%Y%m%d_%H%M%S)

# PostgreSQL backup
pg_dump -h $DB_HOST -U $DB_USER $DB_NAME | gzip > $BACKUP_DIR/db_$DATE.sql.gz

# Keep only last 7 days
find $BACKUP_DIR -name "db_*.sql.gz" -mtime +7 -delete

# Upload to S3 (optional)
aws s3 cp $BACKUP_DIR/db_$DATE.sql.gz s3://navya-rfid-backups/
```

### Add to Crontab

```bash
0 2 * * * /usr/local/bin/backup-navya-rfid.sh
```

### Recovery Procedure

```bash
# List available backups
ls -lah /backups/navya-rfid/

# Restore from backup
gunzip < /backups/navya-rfid/db_20240115_020000.sql.gz | \
  psql -h $DB_HOST -U $DB_USER $DB_NAME
```

## Scaling

### Horizontal Scaling

```yaml
# Kubernetes - Scale replicas
kubectl scale deployment navya-backend --replicas=5 -n navya-rfid
```

### Load Balancing

```nginx
upstream backend_pool {
    server backend1.internal:8000;
    server backend2.internal:8000;
    server backend3.internal:8000;
    
    keepalive 32;
}

server {
    location / {
        proxy_pass http://backend_pool;
    }
}
```

### Database Scaling

- Use connection pooling (PgBouncer)
- Implement read replicas
- Add caching layer (Redis)
- Consider sharding for large datasets

## Monitoring Checklist

- [ ] Health checks configured
- [ ] Alerts set up
- [ ] Log aggregation enabled
- [ ] Metrics collection running
- [ ] Backup verification scheduled
- [ ] Performance baselines established
- [ ] Error tracking enabled

## Security Hardening

```bash
# Firewall rules
ufw allow 22/tcp     # SSH
ufw allow 80/tcp     # HTTP
ufw allow 443/tcp    # HTTPS
ufw deny incoming    # Block all other incoming

# SSH hardening
echo "PermitRootLogin no" >> /etc/ssh/sshd_config
echo "PasswordAuthentication no" >> /etc/ssh/sshd_config
systemctl restart ssh

# Update system regularly
crontab -e
# Add: 0 2 * * 0 apt-get update && apt-get upgrade -y
```

## Post-Deployment

1. Verify all services running
2. Test critical user flows
3. Monitor error logs
4. Check database performance
5. Verify backups
6. Document access procedures
7. Create runbooks
8. Train ops team

---

For questions or issues, refer to the [README.md](README.md) or open an issue.
