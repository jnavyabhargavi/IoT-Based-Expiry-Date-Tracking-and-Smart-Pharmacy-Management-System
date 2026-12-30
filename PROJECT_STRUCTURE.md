# Project Structure Overview

## Directory Tree

```
NAVYA-RFID/
├── .github/
│   └── workflows/
│       └── ci-cd.yml                 # GitHub Actions CI/CD pipeline
│
├── backend/                          # FastAPI Backend
│   ├── app/
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── auth.py              # Authentication endpoints
│   │   │   ├── medicines.py         # Medicine CRUD endpoints
│   │   │   ├── tags.py              # RFID tag endpoints
│   │   │   ├── readings.py          # Reading log endpoints
│   │   │   ├── users.py             # User info endpoints
│   │   │   └── dependencies.py      # JWT verification, role checks
│   │   ├── core/
│   │   │   ├── __init__.py
│   │   │   ├── config.py            # Settings from environment
│   │   │   └── security.py          # Password hashing, JWT handling
│   │   ├── db/
│   │   │   ├── __init__.py
│   │   │   ├── database.py          # SQLAlchemy engine and session
│   │   │   └── base.py              # Declarative base
│   │   ├── models/
│   │   │   ├── __init__.py
│   │   │   └── models.py            # SQLAlchemy ORM models
│   │   ├── schemas/
│   │   │   ├── __init__.py
│   │   │   └── schemas.py           # Pydantic request/response models
│   │   ├── __init__.py
│   │   └── main.py                  # FastAPI app initialization
│   ├── tests/
│   │   ├── __init__.py
│   │   └── test_api.py              # API tests
│   ├── main.py                      # Entry point
│   ├── requirements.txt             # Python dependencies
│   ├── Dockerfile                   # Container image
│   ├── .env.example                 # Environment template
│   └── .gitignore
│
├── frontend/                        # React Frontend
│   ├── src/
│   │   ├── api/
│   │   │   └── client.js            # Axios API client
│   │   ├── components/
│   │   │   ├── Navbar.jsx           # Top navigation bar
│   │   │   ├── ProtectedRoute.jsx   # Route protection
│   │   │   └── ...                  # Other components
│   │   ├── pages/
│   │   │   ├── LoginPage.jsx        # Login form
│   │   │   ├── RegisterPage.jsx     # Registration form
│   │   │   ├── DashboardPage.jsx    # Home page
│   │   │   ├── MedicinesPage.jsx    # Medicine management
│   │   │   ├── TagsPage.jsx         # Tag management
│   │   │   └── ReadingsPage.jsx     # Reading logs
│   │   ├── context/
│   │   │   └── AuthContext.jsx      # Auth state management
│   │   ├── hooks/
│   │   │   └── useAuth.js           # Auth hook
│   │   ├── App.jsx                  # Main app component
│   │   ├── index.js                 # React DOM render
│   │   └── index.css
│   ├── public/
│   │   └── index.html               # HTML template
│   ├── package.json                 # Node dependencies
│   ├── .env.example                 # Environment template
│   ├── Dockerfile                   # Container image
│   ├── .gitignore
│   └── .prettierrc                  # Code formatting
│
├── collector/                       # Raspberry Pi RFID Collector
│   ├── rfid_collector.py            # Main collector script
│   ├── requirements.txt             # Python dependencies
│   ├── tag_mapping.json             # Tag UID to medicine ID mapping
│   ├── rfid-collector.service       # Systemd service file
│   ├── Dockerfile                   # Container image
│   ├── .env.example                 # Environment template
│   └── .gitignore
│
├── database/                        # Database Schema
│   ├── schema.sql                   # PostgreSQL schema
│   └── init.sh                      # Database initialization script
│
├── mosquitto/
│   └── config/
│       └── mosquitto.conf           # MQTT broker configuration
│
├── docker-compose.yml               # Multi-container orchestration
├── Makefile                         # Development commands
├── .editorconfig                    # Editor configuration
├── .gitignore                       # Git ignore rules
├── .env.example                     # Project-level env template
│
├── README.md                        # Main documentation
├── QUICK_START.md                   # 5-minute setup guide
├── API_GUIDE.md                     # API usage examples
├── RPI_SETUP.md                     # Raspberry Pi setup guide
├── CONTRIBUTING.md                 # Contribution guidelines
├── PROJECT_STRUCTURE.md             # This file
├── DEPLOYMENT.md                    # Deployment guide
│
└── deploy.sh                        # Automated deployment script
```

## Key Files by Purpose

### Configuration
- `.env.example` - Environment variables template
- `docker-compose.yml` - Service definitions
- `.editorconfig` - Code style consistency
- `Makefile` - Development commands

### Backend Core
- `backend/app/main.py` - FastAPI application
- `backend/app/core/config.py` - Settings
- `backend/app/core/security.py` - Authentication
- `backend/app/db/database.py` - Database setup

### Backend API
- `backend/app/api/auth.py` - Login/register
- `backend/app/api/medicines.py` - Medicine CRUD
- `backend/app/api/tags.py` - RFID tag CRUD
- `backend/app/api/readings.py` - Readings API
- `backend/app/api/users.py` - User profile

### Frontend Pages
- `frontend/src/pages/LoginPage.jsx` - Authentication
- `frontend/src/pages/DashboardPage.jsx` - Home/overview
- `frontend/src/pages/MedicinesPage.jsx` - Medicine management
- `frontend/src/pages/TagsPage.jsx` - Tag management
- `frontend/src/pages/ReadingsPage.jsx` - Readings view

### Frontend Services
- `frontend/src/api/client.js` - API communication
- `frontend/src/context/AuthContext.jsx` - Auth state
- `frontend/src/hooks/useAuth.js` - Auth hook

### Collector
- `collector/rfid_collector.py` - Main logic
- `collector/tag_mapping.json` - Tag-to-medicine mapping
- `collector/.env.example` - Collector settings

### Documentation
- `README.md` - Complete documentation
- `QUICK_START.md` - 5-minute setup
- `API_GUIDE.md` - API examples with curl
- `RPI_SETUP.md` - Pi hardware and software setup
- `CONTRIBUTING.md` - How to contribute

### CI/CD
- `.github/workflows/ci-cd.yml` - Automated testing and deployment

## Component Interactions

```
┌─────────────────────────────────────────────────────────┐
│                    React Frontend                       │
│  (pages, components, context, hooks)                    │
└────────────────────┬────────────────────────────────────┘
                     │ API calls
                     ▼
┌─────────────────────────────────────────────────────────┐
│                    FastAPI Backend                      │
│  (routes, models, schemas, database)                    │
└──────────┬─────────────────────────────────────┬────────┘
           │ SQL queries                          │ MQTT pub
           ▼                                      ▼
┌──────────────────┐                   ┌──────────────────┐
│   PostgreSQL DB  │                   │  MQTT Broker     │
│   (users,        │                   │  (topic:         │
│    medicines,    │                   │   medicine/tags) │
│    tags,         │                   └────────┬─────────┘
│    readings)     │                            │
└──────────────────┘                            │
                                                │ MQTT sub
                                                ▼
                                    ┌──────────────────────┐
                                    │  Pi Collector        │
                                    │  (Python script)     │
                                    └──────────┬───────────┘
                                               │ reads tags
                                               ▼
                                    ┌──────────────────────┐
                                    │  RFID Reader         │
                                    │  (MFRC522/PN532)     │
                                    └──────────────────────┘
```

## Development Workflow

1. **Local Development**
   - Backend: `python main.py` (runs on port 8000)
   - Frontend: `npm start` (runs on port 3000)
   - Collector: `python rfid_collector.py`

2. **Testing**
   - Backend: `pytest` (unit tests)
   - Frontend: `npm test` (React tests)
   - Run all: `make test`

3. **Docker Development**
   - Build: `docker-compose build`
   - Run: `docker-compose up -d`
   - View logs: `docker-compose logs -f`

4. **Deployment**
   - CI/CD triggers on push to main
   - Automated tests run
   - Docker images built
   - Services deployed

## Technologies Used

### Backend
- **FastAPI** - Web framework
- **SQLAlchemy** - ORM
- **PostgreSQL** - Database
- **Pydantic** - Data validation
- **JWT** - Authentication
- **paho-mqtt** - MQTT client

### Frontend
- **React** - UI framework
- **Material-UI** - Component library
- **React Router** - Routing
- **Axios** - HTTP client
- **JWT Decode** - Token parsing

### Edge/Collector
- **Python** - Language
- **paho-mqtt** - MQTT client
- **pn532-python/mfrc522** - RFID readers

### Infrastructure
- **Docker** - Containerization
- **Docker Compose** - Orchestration
- **Nginx** - Web server (production)
- **GitHub Actions** - CI/CD
- **Mosquitto** - MQTT broker

## Database Schema

### Relationships
```
users (1) ──────┬─────── (M) medicines
               │
               └─────── (M) rfid_tags
                        │
                        └─────── (M) rfid_readings

medicines (1) ──────────── (M) rfid_tags
                          │
                          └─────── (M) rfid_readings
```

## Deployment Architecture

```
┌─────────────────────────────────────────────┐
│         Production Environment              │
├─────────────────────────────────────────────┤
│  ┌─────────────────────────────────────┐   │
│  │  Nginx (Reverse Proxy, TLS)         │   │
│  └────────────┬────────────────────────┘   │
│               │                             │
│       ┌───────┴───────┐                    │
│       │               │                    │
│  ┌────▼────┐   ┌─────▼──────┐             │
│  │ Frontend │   │   Backend  │             │
│  │Container │   │ Container  │             │
│  └──────────┘   └─────┬──────┘             │
│                       │                    │
│  ┌──────────┬─────────┴──────┬───────┐    │
│  │          │                │       │    │
│  ▼          ▼                ▼       ▼    │
│┌─────┐  ┌────────┐  ┌──────────┐  ┌─┐   │
││ DB  │  │ Redis  │  │ Mosquitto│  │?│   │
│└─────┘  │ Cache  │  │ (MQTT)   │  └─┘   │
│         └────────┘  └──────────┘         │
│                                          │
│  Volumes: persistent storage              │
│  Networks: internal service communication│
└─────────────────────────────────────────────┘
```

## Security Architecture

```
User → HTTPS/TLS
      ↓
   Nginx (SSL termination)
      ↓
   FastAPI
      ↓
   JWT Verification
      ↓
   Role-based Authorization
      ↓
   SQL (parameterized queries)
      ↓
   PostgreSQL
```

## For More Information

- **Getting Started**: See [QUICK_START.md](QUICK_START.md)
- **Full Documentation**: See [README.md](README.md)
- **API Reference**: See [API_GUIDE.md](API_GUIDE.md)
- **Pi Setup**: See [RPI_SETUP.md](RPI_SETUP.md)
- **Contributing**: See [CONTRIBUTING.md](CONTRIBUTING.md)
