import Vapor
import Foundation

struct User: Content {
    let id: UUID
    let username: String
    let hashedPassword: String

    init(username: String, password: String) throws {
        self.id = UUID()
        self.username = username
        self.hashedPassword = try Bcrypt.hash(password)
    }
}

struct CreateUserRequest: Content {
    let username: String
    let password: String
}

struct LoginRequest: Content {
    let username: String
    let password: String
}

struct UserResponse: Content {
    let id: UUID
    let username: String
    let message: String
}

struct LoginResponse: Content {
    let token: String
}

struct ErrorResponse: Content {
    let error: String
}

class UserStore: @unchecked Sendable {
    private var users: [String: User] = [:]
    private let queue = DispatchQueue(label: "userstore.queue", attributes: .concurrent)

    static let shared = UserStore()

    private init() {}

    func create(username: String, password: String) throws -> User {
        return try queue.sync(flags: .barrier) {
            guard users[username] == nil else {
                throw Abort(.badRequest, reason: "Username already exists")
            }

            guard !username.isEmpty && !password.isEmpty else {
                throw Abort(.badRequest, reason: "Username and password are required")
            }

            let user = try User(username: username, password: password)
            users[username] = user
            return user
        }
    }

    func find(username: String) -> User? {
        return queue.sync {
            return users[username]
        }
    }

    func find(id: UUID) -> User? {
        return queue.sync {
            return users.values.first { $0.id == id }
        }
    }
}