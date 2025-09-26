import Vapor
import JWT

struct UserController {

    func create(req: Request) async throws -> Response {
        let createRequest = try req.content.decode(CreateUserRequest.self)

        do {
            let user = try UserStore.shared.create(
                username: createRequest.username,
                password: createRequest.password
            )

            let userResponse = UserResponse(
                id: user.id,
                username: user.username,
                message: "User created successfully"
            )

            return try await userResponse.encodeResponse(status: .created, for: req)
        } catch let error as AbortError {
            let errorResponse = ErrorResponse(error: error.reason)
            return try await errorResponse.encodeResponse(status: error.status, for: req)
        }
    }

    func login(req: Request) async throws -> Response {
        let loginRequest = try req.content.decode(LoginRequest.self)

        guard let user = UserStore.shared.find(username: loginRequest.username) else {
            let errorResponse = ErrorResponse(error: "Invalid username or password")
            return try await errorResponse.encodeResponse(status: .unauthorized, for: req)
        }

        let isPasswordValid = try Bcrypt.verify(loginRequest.password, created: user.hashedPassword)
        guard isPasswordValid else {
            let errorResponse = ErrorResponse(error: "Invalid username or password")
            return try await errorResponse.encodeResponse(status: .unauthorized, for: req)
        }

        let payload = UserPayload(userId: user.id)
        let token = try req.jwt.sign(payload)

        let loginResponse = LoginResponse(token: token)
        return try await loginResponse.encodeResponse(for: req)
    }

    func getMe(req: Request) async throws -> Response {
        guard let payload = req.auth.get(UserPayload.self) else {
            let errorResponse = ErrorResponse(error: "Unauthorized")
            return try await errorResponse.encodeResponse(status: .unauthorized, for: req)
        }

        guard let user = UserStore.shared.find(id: payload.userId) else {
            let errorResponse = ErrorResponse(error: "User not found")
            return try await errorResponse.encodeResponse(status: .unauthorized, for: req)
        }

        let userResponse = UserResponse(
            id: user.id,
            username: user.username,
            message: "User profile retrieved successfully"
        )

        return try await userResponse.encodeResponse(for: req)
    }
}

extension UserController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let users = routes.grouped("users")

        users.post(use: create)

        let protected = users.grouped(JWTBearerAuthenticator())
        protected.get("me", use: getMe)
    }
}

struct JWTBearerAuthenticator: AsyncBearerAuthenticator {
    func authenticate(bearer: BearerAuthorization, for request: Request) async throws {
        do {
            let payload = try request.jwt.verify(bearer.token, as: UserPayload.self)
            request.auth.login(payload)
        } catch {
            // Authentication failed
        }
    }
}

extension UserPayload: Authenticatable {}