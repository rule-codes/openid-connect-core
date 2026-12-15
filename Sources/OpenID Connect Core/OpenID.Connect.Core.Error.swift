public import OpenID_Connect

extension OpenID.Connect.Core {
    // UNFROZEN: new parse and validation failures add cases
    public enum Error: Swift::Error, Sendable, Equatable {
        case invalidJSON(IETF.RFC.`8259`.Error)
        case notAnObject
        case missingClaim(String)
        case invalidClaim(String, reason: String)
    }
}
