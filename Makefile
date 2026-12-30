.PHONY: help install test lint format run-backend run-frontend run-collector up down clean

help:
	@echo "NAVYA-RFID Project Commands"
	@echo ""
	@echo "Setup:"
	@echo "  make install          Install all dependencies"
	@echo "  make setup-env        Create environment files"
	@echo ""
	@echo "Development:"
	@echo "  make run-backend      Run FastAPI backend"
	@echo "  make run-frontend     Run React frontend"
	@echo "  make run-collector    Run RFID collector"
	@echo ""
	@echo "Testing:"
	@echo "  make test            Run all tests"
	@echo "  make test-backend    Run backend tests"
	@echo "  make test-frontend   Run frontend tests"
	@echo ""
	@echo "Code Quality:"
	@echo "  make lint            Run linters"
	@echo "  make format          Format code"
	@echo ""
	@echo "Docker:"
	@echo "  make up              Start all services"
	@echo "  make down            Stop all services"
	@echo "  make logs            View service logs"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean           Remove build artifacts and cache"

install:
	cd backend && pip install -r requirements.txt
	cd frontend && npm install
	cd collector && pip install -r requirements.txt

setup-env:
	cp backend/.env.example backend/.env
	cp frontend/.env.example frontend/.env
	cp collector/.env.example collector/.env
	@echo "Environment files created. Update .env files with your settings."

run-backend:
	cd backend && python main.py

run-frontend:
	cd frontend && npm start

run-collector:
	cd collector && python rfid_collector.py

test:
	cd backend && pytest
	cd frontend && npm test -- --passWithNoTests

test-backend:
	cd backend && pytest -v

test-frontend:
	cd frontend && npm test

lint:
	cd backend && flake8 app
	cd frontend && npm run lint || true

format:
	cd backend && black app
	cd frontend && npx prettier --write src

up:
	docker-compose up -d

down:
	docker-compose down

logs:
	docker-compose logs -f

clean:
	find . -type d -name __pycache__ -exec rm -rf {} +
	find . -type d -name .pytest_cache -exec rm -rf {} +
	find . -type f -name .DS_Store -delete
	cd frontend && rm -rf node_modules build dist
	cd backend && rm -rf .pytest_cache *.db

db-init:
	docker-compose exec backend python -c "from app.db.database import engine; from app.db.base import Base; Base.metadata.create_all(bind=engine)"

db-reset:
	docker-compose exec postgres dropdb -U navya_user navya_rfid || true
	docker-compose exec postgres createdb -U navya_user navya_rfid
	make db-init

shell-backend:
	docker-compose exec backend bash

shell-frontend:
	docker-compose exec frontend bash

shell-db:
	docker-compose exec postgres psql -U navya_user -d navya_rfid
