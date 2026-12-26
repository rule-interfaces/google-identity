// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "google-identity",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Google Identity", targets: ["Google Identity"]),
        .library(name: "Google Identity HTTP Client", targets: ["Google Identity HTTP Client"]),
        .library(name: "Google Identity Service", targets: ["Google Identity Service"]),
        .library(name: "Google Identity Test Support", targets: ["Google Identity Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Google Identity HTTP Client: Google's origins over http-client"),
        .trait(name: "Service", description: "Google Identity Service: a service account's key, the assertion it signs, and a session that keeps its access token"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/google-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "Form", "JSON", "Either", "Bearer"]),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["IETF_RFC_3986", "Macros"]),
        .package(url: "https://github.com/rule-codes/form", branch: "main", traits: ["Macros", "IETF_RFC_3986"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax", "Map"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5321", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7515", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7519", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7636", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8017", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/openid-connect-core", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(
            url: "https://github.com/rule-codes/signature",
            branch: "main",
            traits: [.trait(name: "RSA", condition: .when(traits: ["Service"]))]
        ),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "Google Identity",
            dependencies: [
                .product(name: "Google", package: "google-publications"),
                .product(name: "Interface", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Form", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "HTTP Router Reply", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Form", package: "form"),
                .product(name: "Form Macros", package: "form"),
                .product(name: "Form IETF RFC 3986", package: "form"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 7636", package: "ietf-rfc-7636"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "OpenID Connect Core", package: "openid-connect-core"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Google Identity HTTP Client",
            dependencies: [
                .target(name: "Google Identity"),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .target(
            name: "Google Identity Service",
            dependencies: [
                .target(name: "Google Identity"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Service"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Service"])),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 5321", package: "ietf-rfc-5321", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 7515", package: "ietf-rfc-7515", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 7519", package: "ietf-rfc-7519", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259", condition: .when(traits: ["Service"])),
                .product(name: "Signature", package: "signature", condition: .when(traits: ["Service"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Service"])),
            ]
        ),
        .target(
            name: "Google Identity Test Support",
            dependencies: [
                .target(name: "Google Identity")
            ]
        ),
        .testTarget(
            name: "Google Identity Tests",
            dependencies: [
                .target(name: "Google Identity"),
                .target(name: "Google Identity HTTP Client"),
                .target(name: "Google Identity Service"),
                .target(name: "Google Identity Test Support"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Service"])),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 5321", package: "ietf-rfc-5321", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 7515", package: "ietf-rfc-7515", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 7519", package: "ietf-rfc-7519", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 7636", package: "ietf-rfc-7636"),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["Service"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "OpenID Connect Core", package: "openid-connect-core"),
                .product(name: "Signature Test Support", package: "signature", condition: .when(traits: ["Service"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Service"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
