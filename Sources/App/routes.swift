import Vapor

func routes(_ app: Application) throws {
    app.get("health") { req -> Response in
        let formatter = ISO8601DateFormatter()
        let healthResponse = ["status": "ok", "timestamp": formatter.string(from: Date())]
        return try await healthResponse.encodeResponse(for: req)
    }

    try app.register(collection: UserController())

    app.post("login") { req -> Response in
        let controller = UserController()
        return try await controller.login(req: req)
    }
}