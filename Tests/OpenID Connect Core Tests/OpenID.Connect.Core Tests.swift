import OpenID_Connect_Core
import Testing

@Suite
struct `OpenID.Connect.Core Tests` {
    static let userinfo = #"""
        {"sub":"248289761001","name":"Jane Doe","given_name":"Jane","family_name":"Doe","preferred_username":"j.doe","email":"janedoe@example.com","email_verified":true,"picture":"http://example.com/janedoe/me.jpg","locale":"en-US"}
        """#
}

extension `OpenID.Connect.Core Tests` {
    @Test
    func `5.3.2 the example UserInfo response reads`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: Self.userinfo))
        #expect(claims.subject.text == "248289761001")
        #expect(claims.name.full == "Jane Doe")
        #expect(claims.email.address?.address == "janedoe@example.com")
        #expect(claims.email.confirmed?.address == "janedoe@example.com")
        #expect(claims.locale?.value == "en-US")
    }

    @Test
    func `5.1 claims read back to an equal value`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: Self.userinfo))
        #expect(try OpenID.Connect.Core.Claims(decoding: claims.encoded()) == claims)
    }

    @Test
    func `5.3.2 sub is always returned`() {
        #expect(throws: OpenID.Connect.Core.Error.missingClaim("sub")) {
            try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: #"{"name":"Jane Doe"}"#))
        }
    }

    @Test
    func `2 sub is at most 255 ASCII characters`() {
        #expect(throws: OpenID.Connect.Core.Error.self) { try OpenID.Connect.Core.Subject(String(repeating: "a", count: 256)) }
        #expect(throws: OpenID.Connect.Core.Error.self) { try OpenID.Connect.Core.Subject("é") }
        #expect(throws: OpenID.Connect.Core.Error.self) { try OpenID.Connect.Core.Subject("") }
    }

    @Test
    func `5.1 email_verified is a JSON boolean`() {
        #expect(throws: OpenID.Connect.Core.Error.invalidClaim("email_verified", reason: "must be a JSON boolean")) {
            try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: #"{"sub":"1","email_verified":"true"}"#))
        }
    }

    @Test
    func `an unverified address is no verified email`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: #"{"sub":"1","email":"a@example.com","email_verified":false}"#))
        #expect(claims.email.address?.address == "a@example.com")
        #expect(claims.email.confirmed == nil)
    }

    @Test
    func `5.1 claims are written as the members of one object`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: Self.userinfo))
        #expect(String(decoding: claims.encoded(), as: UTF8.self) == Self.userinfo)
        #expect(String(decoding: OpenID.Connect.Core.Claims(subject: try .init("1")).encoded(), as: UTF8.self) == #"{"sub":"1"}"#)
    }

    @Test
    func `5.1 a null claim is an absent claim`() throws {
        let claims = try OpenID.Connect.Core.Claims(
            decoding: [Byte](utf8: #"{"sub":"1","name":null,"email":null,"email_verified":null,"picture":null,"locale":null}"#)
        )
        #expect(claims == OpenID.Connect.Core.Claims(subject: try .init("1")))
    }

    @Test
    func `2 sub of 255 ASCII characters is accepted`() throws {
        let text = String(repeating: "a", count: 254) + "\u{7F}"
        #expect(try OpenID.Connect.Core.Subject(text).text == text)
    }

    @Test(arguments: [
        ("[]", OpenID.Connect.Core.Error.notAnObject),
        (#"{"sub":null}"#, .missingClaim("sub")),
        (#"{"sub":1}"#, .invalidClaim("sub", reason: "must be a JSON string")),
        (#"{"sub":""}"#, .invalidClaim("sub", reason: "must be 1 to 255 ASCII characters")),
        (#"{"sub":"1","name":true}"#, .invalidClaim("name", reason: "must be a JSON string")),
        (#"{"sub":"1","email":"example.com"}"#, .invalidClaim("email", reason: "must be an RFC 5322 address")),
        (#"{"sub":"1","picture":"a b"}"#, .invalidClaim("picture", reason: "must be a URL")),
        (#"{"sub":"1","locale":"e n"}"#, .invalidClaim("locale", reason: "must be a BCP 47 language tag")),
    ])
    func `5.1 a claim of another shape is refused`(text: String, error: OpenID.Connect.Core.Error) {
        #expect(throws: error) { try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: text)) }
    }

    @Test
    func `5.3.2 text that is no JSON is refused with the error of the parser`() {
        let error = #expect(throws: OpenID.Connect.Core.Error.self) { try OpenID.Connect.Core.Claims(decoding: [Byte](utf8: "{")) }
        guard case .invalidJSON = error else {
            Issue.record("expected the error of the parser, got \(String(describing: error))")
            return
        }
    }
}
