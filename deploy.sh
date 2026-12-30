#!/bin/bash

# NAVYA-RFID Deployment Script

set -e

echo "NAVYA-RFID Deployment Script"
echo "=============================="

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed"
    exit 1
fi

# Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose is not installed"
    exit 1
fi

# Create environment files if they don't exist
if [ ! -f backend/.env ]; then
    echo "Creating backend/.env..."
    cp backend/.env.example backend/.env
fi

if [ ! -f frontend/.env ]; then
    echo "Creating frontend/.env..."
    cp frontend/.env.example frontend/.env
fi

if [ ! -f collector/.env ]; then
    echo "Creating collector/.env..."
    cp collector/.env.example collector/.env
fi

# Build and start services
echo "Building services..."
docker-compose build

echo "Starting services..."
docker-compose up -d

echo "Waiting for services to start..."
sleep 10

# Initialize database
echo "Initializing database..."
docker-compose exec -T backend python -c "from app.db.database import engine; from app.db.base import Base; Base.metadata.create_all(bind=engine)"

echo ""
echo "=============================="
echo "Deployment complete!"
echo "=============================="
echo ""
echo "Access the application at:"
echo "  Frontend: http://localhost:3000"
echo "  API Docs: http://localhost:8000/docs"
echo "  Health Check: http://localhost:8000/health"
echo ""
echo "Default credentials (register a new account):"
echo "  Username: admin"
echo "  Email: admin@example.com"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f"
echo ""
echo "To stop services:"
echo "  docker-compose down"
