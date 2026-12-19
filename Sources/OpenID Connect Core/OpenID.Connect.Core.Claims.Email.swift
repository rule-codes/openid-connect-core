public import OpenID_Connect

extension OpenID.Connect.Core.Claims {
    public struct Email: Hashable, Sendable {
        public let address: IETF.RFC.`5322`.Mailbox?
        public let verified: Bool?

        public init(address: IETF.RFC.`5322`.Mailbox? = nil, verified: Bool? = nil) {
            self.address = address
            self.verified = verified
        }
    }
}

extension OpenID.Connect.Core.Claims.Email {
    public var confirmed: IETF.RFC.`5322`.Mailbox? {
        verified == true ? address : nil
    }
}
