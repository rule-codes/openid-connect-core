public import OpenID_Connect

extension OpenID.Connect.Core.Claims {
    public struct Name: Hashable, Sendable {
        public let full: String?
        public let given: String?
        public let family: String?

        public init(full: String? = nil, given: String? = nil, family: String? = nil) {
            self.full = full
            self.given = given
            self.family = family
        }
    }
}
