# REST API with Vapor

A simple REST API for user management built with Swift and Vapor framework, featuring JWT authentication.

## Features

- User registration
- User authentication with JWT tokens
- Protected user profile endpoint
- In-memory data storage
- Comprehensive error handling

## Setup Instructions

### Prerequisites
- Swift 5.9 or later (for native development)
- Docker and Docker Compose (for containerized deployment)
- macOS 13+ or Linux

### Option 1: Native Development

1. Clone or navigate to the project directory
2. Install dependencies using Swift Package Manager:
   ```bash
   swift package resolve
   ```

3. Build the project:
   ```bash
   swift build
   ```

4. Run the application:
   ```bash
   swift run
   ```

### Option 2: Docker Development (Recommended)

1. Build and run with Docker:
   ```bash
   docker build -t vapor-api .
   docker run -p 8080:8080 -e JWT_SECRET=your-secret-key vapor-api
   ```

2. Or use Docker Compose for easier development:
   ```bash
   docker-compose up
   ```

The server will start on `http://localhost:8080`

## API Endpoints

### 1. Create User
**POST** `/users`

Create a new user account.

**Request Body:**
```json
{
    "username": "testuser",
    "password": "password123"
}
```

**Success Response (201):**
```json
{
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "testuser",
    "message": "User created successfully"
}
```

**Error Response (400):**
```json
{
    "error": "Username already exists"
}
```

### 2. Login
**POST** `/login`

Authenticate user and receive JWT token.

**Request Body:**
```json
{
    "username": "testuser",
    "password": "password123"
}
```

**Success Response (200):**
```json
{
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Error Response (401):**
```json
{
    "error": "Invalid username or password"
}
```

### 3. Get User Profile
**GET** `/users/me`

Get authenticated user's profile (requires JWT token).

**Headers:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Success Response (200):**
```json
{
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "testuser",
    "message": "User profile retrieved successfully"
}
```

**Error Response (401):**
```json
{
    "error": "User not found"
}
```

## Testing with curl

### Health Check:
```bash
curl http://localhost:8080/health
```

### 1. Create a new user:
```bash
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"username": "testuser", "password": "password123"}'
```

### 2. Login to get JWT token:
```bash
curl -X POST http://localhost:8080/login \
  -H "Content-Type: application/json" \
  -d '{"username": "testuser", "password": "password123"}'
```

### 3. Access protected endpoint (replace TOKEN with actual token from login):
```bash
curl -X GET http://localhost:8080/users/me \
  -H "Authorization: Bearer TOKEN"
```

### Testing with Docker:
If running in Docker, the endpoints remain the same. Make sure the container is running:
```bash
docker ps  # Check if container is running
docker-compose ps  # Or check compose services
```

## Environment Variables

- `JWT_SECRET`: Secret key for JWT signing (defaults to "secret-key" if not set)

## Error Handling

The API returns appropriate HTTP status codes:
- `200`: Success
- `201`: Created
- `400`: Bad Request (invalid input)
- `401`: Unauthorized (authentication failed)

All error responses include a descriptive error message in JSON format.

## Security Features

- Passwords are hashed using bcrypt
- JWT tokens expire after 24 hours
- Protected endpoints require valid JWT authentication
- Thread-safe in-memory user storage

## Docker Support

This application includes full Docker support for easy deployment and development.

### Docker Commands

#### Build the Docker image:
```bash
docker build -t vapor-rest-api .
```

#### Run the container:
```bash
docker run -d \
  --name vapor-api \
  -p 8080:8080 \
  -e JWT_SECRET=your-production-secret \
  -e LOG_LEVEL=info \
  vapor-rest-api
```

#### Using Docker Compose:
```bash
# Start the application
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the application
docker-compose down
```

### Docker Environment Variables

- `JWT_SECRET`: JWT signing secret (required in production)
- `LOG_LEVEL`: Logging level (debug, info, notice, warning, error, critical)

### Health Check

The application includes a health endpoint for monitoring:

```bash
curl http://localhost:8080/health
```

Response:
```json
{
  "status": "ok",
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Production Deployment

For production deployment with nginx reverse proxy:

```bash
docker-compose --profile production up -d
```

This will start both the Vapor API and an nginx reverse proxy for better performance and security.

### Docker Image Details

- **Base Image**: Ubuntu 22.04 (runtime)
- **Build Image**: Swift 5.9 on Ubuntu Jammy
- **User**: Non-root `vapor` user for security
- **Port**: 8080
- **Health Check**: Built-in health endpoint monitoring
- **Size**: Optimized multi-stage build for minimal image size