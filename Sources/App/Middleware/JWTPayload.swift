import JWT
import Vapor

struct UserPayload: JWTPayload {
    var sub: SubjectClaim
    var exp: ExpirationClaim
    var userId: UUID

    init(userId: UUID) {
        self.sub = SubjectClaim(value: userId.uuidString)
        self.exp = ExpirationClaim(value: Date().addingTimeInterval(60 * 60 * 24))
        self.userId = userId
    }

    func verify(using signer: JWTSigner) throws {
        try self.exp.verifyNotExpired()
    }
}