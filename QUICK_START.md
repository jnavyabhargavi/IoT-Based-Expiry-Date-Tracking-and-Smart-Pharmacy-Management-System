# NAVYA-RFID Quick Start Guide

Get up and running with NAVYA-RFID in 5 minutes!

## Prerequisites

- Docker and Docker Compose installed
- 2GB RAM available
- Port 3000, 5432, 8000, 1883 available

## Quick Start

### 1. Clone and Setup

```bash
cd ~/Documents/Projects/NAVYA-RFID
cp .env.example .env
```

### 2. Start Services

```bash
docker-compose up -d
```

Wait 30 seconds for services to fully start.

### 3. Access the Application

- **Frontend**: http://localhost:3000
- **API Docs**: http://localhost:8000/docs
- **Health Check**: http://localhost:8000/health

### 4. Create Your First Account

1. Go to http://localhost:3000
2. Click "Register"
3. Enter:
   - Username: `testuser`
   - Email: `test@example.com`
   - Password: `securepass123`
   - Role: `User`
4. Click "Register"

### 5. Login

After registration, you'll be logged in automatically.

### 6. Add a Medicine

1. Go to "Medicines" tab
2. Click "Add Medicine"
3. Fill in:
   - Name: `Aspirin`
   - Batch Number: `ASP-2024-001`
   - Expiry Date: Pick a date in the future
   - Description: `Pain reliever`
4. Click "Add"

### 7. Create an RFID Tag

1. Go to "Tags" tab
2. Click "Add Tag"
3. Fill in:
   - Tag UID: `AA:BB:CC:DD`
   - Medicine: Select the Aspirin you just created
   - Location: `Warehouse A`
4. Click "Add"

### 8. View Readings

1. Go to "Readings" tab
2. You'll see readings collected from RFID tags

## Common Commands

### View Logs

```bash
docker-compose logs -f
```

### Stop Services

```bash
docker-compose down
```

### Reset Database

```bash
docker-compose exec backend python -c "from app.db.database import engine; from app.db.base import Base; Base.metadata.drop_all(bind=engine); Base.metadata.create_all(bind=engine)"
```

### Access API Directly

```bash
# Get health status
curl http://localhost:8000/health

# View API documentation
# Visit http://localhost:8000/docs
```

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Frontend (React)                     │
│                    Port 3000                            │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│              Backend API (FastAPI)                      │
│              Port 8000                                  │
└────────────────────┬────────────────────────────────────┘
         ┌───────────┴───────────┐
         │                       │
┌────────▼──────┐       ┌────────▼──────┐
│ PostgreSQL    │       │ MQTT Broker   │
│ Port 5432     │       │ Port 1883     │
└───────────────┘       └────────┬──────┘
                                 │
                         ┌───────▼──────┐
                         │ RFID         │
                         │ Collector    │
                         │ (Raspberry Pi)
                         └──────────────┘
```

## Example Workflows

### Scenario 1: Track Medicine Location

1. Admin adds medicine to system
2. Warehouse staff assigns RFID tag
3. Raspberry Pi reads tag at different locations
4. System logs readings with timestamps
5. View history in dashboard

### Scenario 2: Monitor Expiry

1. Set expiry date when adding medicine
2. System alerts when expiry is approaching
3. View all medicines by expiry date

### Scenario 3: Inventory Management

1. Warehouse owner adds stock
2. Tags track movement
3. System counts items by location
4. Reports show inventory levels

## Troubleshooting

### Services Won't Start

```bash
# Check Docker status
docker ps -a

# View error logs
docker-compose logs

# Restart all services
docker-compose restart
```

### Can't Access Frontend

- Check if port 3000 is already in use
- Wait 30 seconds for services to start
- Clear browser cache

### Database Connection Error

```bash
# Reset database
docker-compose exec postgres psql -U navya_user -d navya_rfid -c "SELECT 1;"

# Recreate database
docker-compose down -v
docker-compose up -d
```

### Forgot Password?

You'll need to register a new account. Admin can delete users via database if needed.

## Next Steps

- Read [README.md](README.md) for detailed documentation
- Check [API_GUIDE.md](API_GUIDE.md) for API examples
- Set up [Raspberry Pi collector](RPI_SETUP.md)
- Configure [CI/CD pipeline](.github/workflows/ci-cd.yml)

## Support

- Check [documentation files](.)
- Review [API documentation](http://localhost:8000/docs) when running
- Check logs for errors: `docker-compose logs -f`

## Security Notes

⚠️ **For Development Only**

- Default settings use simple configuration
- Change SECRET_KEY in production
- Use strong passwords
- Enable HTTPS in production
- Keep credentials secure

## Performance Tips

- Frontend runs on Node.js server (can use Nginx in production)
- Database indexed for quick queries
- MQTT for efficient IoT communication
- Collector batches readings

## File Structure

```
NAVYA-RFID/
├── backend/             # FastAPI application
├── frontend/            # React application
├── collector/           # Raspberry Pi collector
├── database/            # SQL schemas
├── docker-compose.yml   # Service orchestration
├── README.md            # Full documentation
├── API_GUIDE.md         # API examples
├── RPI_SETUP.md         # Pi setup guide
└── QUICK_START.md       # This file
```

## Production Deployment

For production:

1. Use separate database server
2. Configure environment variables properly
3. Set up SSL/TLS certificates
4. Use Kubernetes or Docker Swarm
5. Implement monitoring and alerting
6. Regular backups

See [README.md](README.md) for detailed deployment info.

---

**Happy tracking!** 🎯📱
