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
        let claims = try OpenID.Connect.Core.Claims(decoding: Array(Self.userinfo.utf8))
        #expect(claims.subject.text == "248289761001")
        #expect(claims.name.full == "Jane Doe")
        #expect(claims.email.address?.address == "janedoe@example.com")
        #expect(claims.email.confirmed?.address == "janedoe@example.com")
        #expect(claims.locale?.value == "en-US")
    }

    @Test
    func `5.1 claims read back to an equal value`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: Array(Self.userinfo.utf8))
        #expect(try OpenID.Connect.Core.Claims(decoding: claims.encoded()) == claims)
    }

    @Test
    func `5.3.2 sub is always returned`() {
        #expect(throws: OpenID.Connect.Core.Error.missingClaim("sub")) {
            try OpenID.Connect.Core.Claims(decoding: Array(#"{"name":"Jane Doe"}"#.utf8))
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
            try OpenID.Connect.Core.Claims(decoding: Array(#"{"sub":"1","email_verified":"true"}"#.utf8))
        }
    }

    @Test
    func `an unverified address is no verified email`() throws {
        let claims = try OpenID.Connect.Core.Claims(decoding: Array(#"{"sub":"1","email":"a@example.com","email_verified":false}"#.utf8))
        #expect(claims.email.address?.address == "a@example.com")
        #expect(claims.email.confirmed == nil)
    }
}
