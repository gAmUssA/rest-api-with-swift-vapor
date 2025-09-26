Project One: Simple REST API with Vapor
Overview
Build a REST API for user management using Swift and the Vapor framework. The API handles user creation, login, and profile retrieval, secured with JWT authentication. The project includes both native Swift development and Docker containerization for production deployment.

Requirements

Language: Swift (latest stable version)
Framework: Vapor (latest stable version)
Endpoints:
POST /users: Create a user
Request: JSON with username (string), password (string)
Response: JSON with user ID and success message (201 on success, 400 on invalid input)

POST /login: Authenticate user
Request: JSON with username and password
Response: JSON with JWT token (200 on success, 401 on failure)

GET /users/me: Fetch authenticated user's profile
Request: JWT token in Authorization header
Response: JSON with user details (200 on success, 401 on unauthorized)

GET /health: Health monitoring endpoint
Request: No parameters required
Response: JSON with status and timestamp (200 on success)

Authentication: Use Vapor's JWT middleware to secure /users/me
Data Storage: In-memory storage (no database required)
Error Handling:
Return 400 for invalid JSON or missing fields
Return 401 for authentication failures
Include meaningful error messages in JSON responses

Docker Deployment:
Multi-stage Dockerfile using Swift 5.9 base images
Docker Compose configuration for easy deployment
Health checks using /health endpoint for container monitoring
Environment variable support:
JWT_SECRET: Custom JWT signing secret (required for production)
LOG_LEVEL: Configurable logging level (debug, info, warning, error)
Server configured to bind to 0.0.0.0:8080 for container networking
Production-ready containerization with non-root user

Documentation:
Inline comments explaining key logic (e.g., routing, JWT setup, Docker configuration)
README with:
Native setup instructions (install Vapor, run swift run)
Docker deployment instructions (docker-compose up)
Example curl commands for testing endpoints
Environment variable configuration guide

Environment: Compatible with macOS, Linux, and Docker containers
Dependencies: Minimal, use only Vapor and its JWT module
Code Style: Clean, modular structure with clear function names
Containerization: Full Docker support with multi-stage builds and health monitoring
