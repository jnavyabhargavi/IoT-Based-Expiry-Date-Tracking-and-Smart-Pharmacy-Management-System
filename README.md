# NAVYA-RFID Project

Complete RFID tag management and tracking system for medicines.

## Architecture

```
Raspberry Pi (RFID Reader)
    ↓
Collector (Python)
    ↓
MQTT Broker
    ↓
Backend API (FastAPI)
    ↓
PostgreSQL Database
    ↓
Frontend (React)
    ↓
Web UI
```

## Project Structure

```
NAVYA-RFID/
├── backend/              # FastAPI backend
│   ├── app/
│   │   ├── api/         # API routes
│   │   ├── core/        # Config and security
│   │   ├── db/          # Database
│   │   ├── models/      # SQLAlchemy models
│   │   └── schemas/     # Pydantic schemas
│   ├── tests/           # Unit tests
│   └── requirements.txt
├── frontend/            # React frontend
│   ├── src/
│   │   ├── api/         # API client
│   │   ├── components/  # React components
│   │   ├── pages/       # Page components
│   │   ├── context/     # React context
│   │   └── hooks/       # Custom hooks
│   └── package.json
├── collector/           # Raspberry Pi collector
│   ├── rfid_collector.py
│   └── tag_mapping.json
├── database/            # DB schema and migrations
│   └── schema.sql
├── docker-compose.yml   # Container orchestration
└── .github/workflows/   # CI/CD pipelines
```

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Python 3.11+
- Node.js 18+
- PostgreSQL 16 (if running locally)

### Quick Start with Docker

1. Clone the repository
2. Copy environment files:
   ```bash
   cp backend/.env.example backend/.env
   cp frontend/.env.example frontend/.env
   cp collector/.env.example collector/.env
   ```

3. Update environment variables in `.env` files

4. Start all services:
   ```bash
   docker-compose up -d
   ```

5. Initialize database:
   ```bash
   docker-compose exec backend python -c "from app.db.database import engine; from app.db.base import Base; Base.metadata.create_all(bind=engine)"
   ```

6. Access the application:
   - Frontend: http://localhost:3000
   - API Docs: http://localhost:8000/docs
   - API Health: http://localhost:8000/health

### Local Development

#### Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt

# Create .env file
cp .env.example .env

# Run development server
python main.py
```

#### Frontend

```bash
cd frontend
npm install
npm start
```

#### Collector

```bash
cd collector
pip install -r requirements.txt

# Create .env file
cp .env.example .env

# Run collector
python rfid_collector.py
```

## API Documentation

### Authentication

All API endpoints (except `/auth/register` and `/auth/login`) require a JWT token:

```
Authorization: Bearer <token>
```

### Key Endpoints

**Auth:**
- `POST /api/v1/auth/register` - Register new user
- `POST /api/v1/auth/login` - Login user

**Medicines:**
- `GET /api/v1/medicines/` - List medicines
- `POST /api/v1/medicines/` - Create medicine (admin/warehouse)
- `GET /api/v1/medicines/{id}` - Get medicine details
- `PUT /api/v1/medicines/{id}` - Update medicine (admin/warehouse)
- `DELETE /api/v1/medicines/{id}` - Delete medicine (admin)

**RFID Tags:**
- `GET /api/v1/tags/` - List tags
- `POST /api/v1/tags/` - Create tag (admin/warehouse)
- `GET /api/v1/tags/{id}` - Get tag details
- `PUT /api/v1/tags/{id}` - Update tag (admin/warehouse)
- `DELETE /api/v1/tags/{id}` - Delete tag (admin/warehouse)

**Readings:**
- `GET /api/v1/readings/` - List readings
- `POST /api/v1/readings/` - Create reading
- `GET /api/v1/readings/tag/{tag_id}` - Get tag readings

**Users:**
- `GET /api/v1/users/me` - Get current user info

## User Roles

- **Admin**: Full control over system, can manage all medicines, tags, users
- **User**: Can view own medicines and readings
- **Warehouse Owner**: Can manage medicines and tags, view inventory

## Database Schema

### Users Table
```sql
id, username, email, password_hash, role, created_at, updated_at, is_active
```

### Medicines Table
```sql
id, name, batch_number, expiry_date, description, owner_id, created_at, updated_at
```

### RFID Tags Table
```sql
id, tag_uid, medicine_id, location, owner_id, last_seen, created_at, updated_at
```

### RFID Readings Table
```sql
id, tag_id, medicine_id, location, signal_strength, timestamp, created_at
```

## MQTT Integration

The collector publishes RFID readings to the MQTT broker:

**Topic:** `medicine/tags`

**Payload:**
```json
{
  "uid": "AA:BB:CC:DD",
  "medicine_id": 1,
  "location": "Warehouse A",
  "signal_strength": -65,
  "timestamp": "2024-01-15T10:30:00Z"
}
```

## Security Considerations

1. **HTTPS**: Enable TLS for all production deployments
2. **JWT Secret**: Use strong, random SECRET_KEY in production
3. **Environment Variables**: Store sensitive data in `.env` files (not in git)
4. **Database Backups**: Regular backups of PostgreSQL data
5. **CORS**: Configure appropriate CORS origins for production
6. **Rate Limiting**: Consider adding rate limiting for API endpoints

## Deployment

### Docker Compose

```bash
docker-compose -f docker-compose.yml up -d
```

### Kubernetes

Create appropriate Kubernetes manifests for production deployment.

### Raspberry Pi

1. Install Python 3.11+
2. Clone collector to Pi
3. Install dependencies: `pip install -r requirements.txt`
4. Create `.env` file with configuration
5. Set up systemd service: `sudo cp rfid-collector.service /etc/systemd/system/`
6. Enable and start: `sudo systemctl enable rfid-collector && sudo systemctl start rfid-collector`

## Testing

### Backend Tests

```bash
cd backend
pytest
```

### Frontend Tests

```bash
cd frontend
npm test
```

## CI/CD

GitHub Actions pipeline configured in `.github/workflows/ci-cd.yml`:
- Runs tests on push/PR
- Builds Docker images
- Deploys on main branch

## Monitoring

- Check backend logs: `docker-compose logs backend`
- Check collector logs: `docker-compose logs collector`
- Monitor database: Connect to PostgreSQL on port 5432

## Contributing

1. Create feature branch from `develop`
2. Make changes and write tests
3. Submit pull request
4. After review, merge to `develop` then `main`

## License

MIT

## Support

For issues, feature requests, or questions, open an issue in the repository.
