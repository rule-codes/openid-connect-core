#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8259
    import OpenID_Connect_Core
    import Testing

    extension Allocations {
        static let claimsSubject: OpenID.Connect.Core.Subject = {
            do throws(OpenID.Connect.Core.Error) {
                return try OpenID.Connect.Core.Subject("248289761001")
            } catch {
                preconditionFailure("the subject is valid")
            }
        }()
        static let claimsValue = OpenID.Connect.Core.Claims(subject: claimsSubject, preferredUsername: "j.doe")
        static let claimsObject: IETF.RFC.`8259`.Object = claimsValue.json
        static let claimsBytes: [UInt8] = claimsValue.encoded()

        @Test
        func `Claims.init(subject:)`() {
            Self.record(
                "OpenID.Connect.Core.Claims.init(subject:name:preferredUsername:email:picture:locale:)",
                expected: 0
            ) { Benchmark.consume(OpenID.Connect.Core.Claims(subject: Self.claimsSubject)) }
        }

        @Test
        func `Claims.verifiedEmail`() {
            Self.record("OpenID.Connect.Core.Claims.verifiedEmail", expected: 0) {
                Benchmark.consume(Self.claimsValue.email.confirmed)
            }
        }

        @Test
        func `Claims.json`() {
            Self.record("OpenID.Connect.Core.Claims.json", expected: 4) { Benchmark.consume(Self.claimsValue.json) }
        }

        @Test
        func `Claims.encoded()`() {
            Self.record("OpenID.Connect.Core.Claims.encoded()", expected: 8) {
                Benchmark.consume(Self.claimsValue.encoded())
            }
        }

        @Test
        func `Claims.init(json:)`() {
            Self.record("OpenID.Connect.Core.Claims.init(json:)", expected: 0) {
                do throws(OpenID.Connect.Core.Error) {
                    Benchmark.consume(try OpenID.Connect.Core.Claims(json: Self.claimsObject))
                } catch {}
            }
        }

        @Test
        func `Claims.init(decoding:)`() {
            Self.record("OpenID.Connect.Core.Claims.init(decoding:)", expected: 60) {
                do throws(OpenID.Connect.Core.Error) {
                    Benchmark.consume(try OpenID.Connect.Core.Claims(decoding: Self.claimsBytes))
                } catch {}
            }
        }
    }
#endif
