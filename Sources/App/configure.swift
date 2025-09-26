import Vapor
import JWT

public func configure(_ app: Application) async throws {
    app.middleware.use(ErrorMiddleware.default(environment: app.environment))

    let signerKey = Environment.get("JWT_SECRET") ?? "secret-key"
    app.jwt.signers.use(.hs256(key: signerKey))

    // Configure server to bind to all interfaces
    app.http.server.configuration.hostname = "0.0.0.0"
    app.http.server.configuration.port = 8080

    try routes(app)
}