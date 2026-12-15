public import OpenID_Connect

extension OpenID.Connect.Core {
    public struct Subject: Hashable, Sendable {
        public let text: String

        public init(_ text: String) throws(OpenID.Connect.Core.Error) {
            guard !text.isEmpty, text.utf8.count <= 255, text.utf8.allSatisfy({ $0 < 0x80 }) else {
                throw .invalidClaim("sub", reason: "must be 1 to 255 ASCII characters")
            }
            self.text = text
        }
    }
}
