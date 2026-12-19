internal import Byte
public import OpenID_Connect

extension OpenID.Connect.Core {
    // UNFROZEN: holds a subset of the standard claims of section 5.1; more will be added
    public struct Claims: Hashable, Sendable {
        public let subject: Subject
        public let name: Name
        public let preferredUsername: String?
        public let email: Email
        public let picture: IETF.RFC.`3986`.URI?
        public let locale: IETF.RFC.`5646`.Tag?

        public init(
            subject: Subject,
            name: Name = Name(),
            preferredUsername: String? = nil,
            email: Email = Email(),
            picture: IETF.RFC.`3986`.URI? = nil,
            locale: IETF.RFC.`5646`.Tag? = nil
        ) {
            self.subject = subject
            self.name = name
            self.preferredUsername = preferredUsername
            self.email = email
            self.picture = picture
            self.locale = locale
        }
    }
}

extension OpenID.Connect.Core.Claims {
    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["sub": .string(subject.text)]
        if let full = name.full { object["name"] = .string(full) }
        if let given = name.given { object["given_name"] = .string(given) }
        if let family = name.family { object["family_name"] = .string(family) }
        if let preferredUsername { object["preferred_username"] = .string(preferredUsername) }
        if let address = email.address { object["email"] = .string(address.address) }
        if let verified = email.verified { object["email_verified"] = .bool(verified) }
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
            name: Name(
                full: try Self.string(object, "name"),
                given: try Self.string(object, "given_name"),
                family: try Self.string(object, "family_name")
            ),
            preferredUsername: try Self.string(object, "preferred_username"),
            email: Email(address: email, verified: verified),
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
