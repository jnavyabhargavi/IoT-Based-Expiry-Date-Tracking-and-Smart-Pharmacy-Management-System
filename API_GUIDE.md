# NAVYA-RFID API Setup Guide

## Authentication Flow

### 1. Register User
```bash
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "securepassword",
    "role": "user"
  }'
```

### 2. Login
```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "securepassword"
  }'
```

Response:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### 3. Use Token for Protected Endpoints
```bash
TOKEN="your-access-token-here"

curl -X GET http://localhost:8000/api/v1/users/me \
  -H "Authorization: Bearer $TOKEN"
```

## Create Medicine

```bash
TOKEN="your-access-token-here"

curl -X POST http://localhost:8000/api/v1/medicines/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Aspirin",
    "batch_number": "ASP-2024-001",
    "expiry_date": "2025-12-31T23:59:59Z",
    "description": "Pain reliever"
  }'
```

## Create RFID Tag

```bash
TOKEN="your-access-token-here"

curl -X POST http://localhost:8000/api/v1/tags/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tag_uid": "AA:BB:CC:DD",
    "medicine_id": 1,
    "location": "Warehouse A"
  }'
```

## Create RFID Reading

```bash
TOKEN="your-access-token-here"

curl -X POST http://localhost:8000/api/v1/readings/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tag_id": 1,
    "medicine_id": 1,
    "location": "Warehouse A",
    "signal_strength": -65,
    "timestamp": "2024-01-15T10:30:00Z"
  }'
```

## Get User Info

```bash
TOKEN="your-access-token-here"

curl -X GET http://localhost:8000/api/v1/users/me \
  -H "Authorization: Bearer $TOKEN"
```

## List Medicines

```bash
TOKEN="your-access-token-here"

curl -X GET http://localhost:8000/api/v1/medicines/ \
  -H "Authorization: Bearer $TOKEN"
```

## List Tags

```bash
TOKEN="your-access-token-here"

curl -X GET http://localhost:8000/api/v1/tags/ \
  -H "Authorization: Bearer $TOKEN"
```

## List Readings

```bash
TOKEN="your-access-token-here"

curl -X GET "http://localhost:8000/api/v1/readings/?limit=50&skip=0" \
  -H "Authorization: Bearer $TOKEN"
```

## API Response Examples

### Success Response (201 Created)
```json
{
  "id": 1,
  "tag_uid": "AA:BB:CC:DD",
  "medicine_id": 1,
  "location": "Warehouse A",
  "owner_id": 1,
  "last_seen": null,
  "created_at": "2024-01-15T10:30:00",
  "updated_at": "2024-01-15T10:30:00"
}
```

### Error Response (400 Bad Request)
```json
{
  "detail": "Tag UID already exists"
}
```

### Error Response (401 Unauthorized)
```json
{
  "detail": "Invalid or expired token"
}
```

### Error Response (403 Forbidden)
```json
{
  "detail": "Insufficient permissions"
}
```

## Testing with Postman

1. Create a new Postman collection
2. Set base URL: `http://localhost:8000`
3. Set up auth token in collection variables
4. Create requests for each endpoint

Example Postman environment:
```json
{
  "id": "1",
  "name": "NAVYA-RFID Local",
  "values": [
    {
      "key": "base_url",
      "value": "http://localhost:8000",
      "type": "string"
    },
    {
      "key": "token",
      "value": "",
      "type": "string"
    }
  ]
}
```

## Pagination

For list endpoints that support pagination:

```bash
curl -X GET "http://localhost:8000/api/v1/readings/?limit=100&skip=0" \
  -H "Authorization: Bearer $TOKEN"
```

- `limit`: Number of items per page (default: 100)
- `skip`: Number of items to skip (default: 0)
