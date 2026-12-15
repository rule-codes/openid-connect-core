internal import Byte
public import OpenID_Connect

extension OpenID.Connect.Core {
    // UNFROZEN: holds a subset of the standard claims of section 5.1; more will be added
    public struct Claims: Hashable, Sendable {
        public let subject: Subject
        public let name: String?
        public let givenName: String?
        public let familyName: String?
        public let preferredUsername: String?
        public let email: IETF.RFC.`5322`.Mailbox?
        public let emailVerified: Bool?
        public let picture: IETF.RFC.`3986`.URI?
        public let locale: IETF.RFC.`5646`.Tag?

        public init(
            subject: Subject,
            name: String? = nil,
            givenName: String? = nil,
            familyName: String? = nil,
            preferredUsername: String? = nil,
            email: IETF.RFC.`5322`.Mailbox? = nil,
            emailVerified: Bool? = nil,
            picture: IETF.RFC.`3986`.URI? = nil,
            locale: IETF.RFC.`5646`.Tag? = nil
        ) {
            self.subject = subject
            self.name = name
            self.givenName = givenName
            self.familyName = familyName
            self.preferredUsername = preferredUsername
            self.email = email
            self.emailVerified = emailVerified
            self.picture = picture
            self.locale = locale
        }
    }
}

extension OpenID.Connect.Core.Claims {
    public var verifiedEmail: IETF.RFC.`5322`.Mailbox? {
        emailVerified == true ? email : nil
    }

    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["sub": .string(subject.text)]
        if let name { object["name"] = .string(name) }
        if let givenName { object["given_name"] = .string(givenName) }
        if let familyName { object["family_name"] = .string(familyName) }
        if let preferredUsername { object["preferred_username"] = .string(preferredUsername) }
        if let email { object["email"] = .string(email.address) }
        if let emailVerified { object["email_verified"] = .bool(emailVerified) }
        if let picture { object["picture"] = .string(picture.value) }
        if let locale { object["locale"] = .string(locale.value) }
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(OpenID.Connect.Core.Error) {
        guard let sub = try Self.string(object, "sub") else { throw .missingClaim("sub") }
        var email: IETF.RFC.`5322`.Mailbox?
        if let text = try Self.string(object, "email") {
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                email = try IETF.RFC.`5322`.Mailbox(text)
            } catch {
                throw .invalidClaim("email", reason: "must be an RFC 5322 address")
            }
        }
        var picture: IETF.RFC.`3986`.URI?
        if let text = try Self.string(object, "picture") {
            do throws(IETF.RFC.`3986`.Error) {
                picture = try IETF.RFC.`3986`.URI(text)
            } catch {
                throw .invalidClaim("picture", reason: "must be a URL")
            }
        }
        var locale: IETF.RFC.`5646`.Tag?
        if let text = try Self.string(object, "locale") {
            do throws(IETF.RFC.`5646`.Error) {
                locale = try IETF.RFC.`5646`.Tag(text)
            } catch {
                throw .invalidClaim("locale", reason: "must be a BCP 47 language tag")
            }
        }
        var verified: Bool?
        if let value = object["email_verified"], !value.isNull {
            guard let bool = value.bool else { throw .invalidClaim("email_verified", reason: "must be a JSON boolean") }
            verified = bool
        }
        self.init(
            subject: try OpenID.Connect.Core.Subject(sub),
            name: try Self.string(object, "name"),
            givenName: try Self.string(object, "given_name"),
            familyName: try Self.string(object, "family_name"),
            preferredUsername: try Self.string(object, "preferred_username"),
            email: email,
            emailVerified: verified,
            picture: picture,
            locale: locale
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(OpenID.Connect.Core.Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
        } catch {
            throw .invalidJSON(error)
        }
        guard let object = value.object else { throw .notAnObject }
        try self.init(json: object)
    }

    static func string(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(OpenID.Connect.Core.Error) -> String? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let string = value.string else { throw .invalidClaim(name, reason: "must be a JSON string") }
        return string
    }
}
