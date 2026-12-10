// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "DRUG I",
    platforms: [.iOS("17.0")],
    products: [
        .iOSApplication(
            name: "DRUG I",
            targets: ["AppModule"],
            bundleIdentifier: "com.example.drugi",
            teamIdentifier: "",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .cloud),
            accentColor: .presetColor(.red),
            supportedDeviceFamilies: [.phone],
            supportedInterfaceOrientations: [.portrait]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: ".",
            resources: [.copy("drugs.json")]
        )
    ]
)
