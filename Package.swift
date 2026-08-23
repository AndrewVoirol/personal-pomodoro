// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PersonalPomodoro",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "PersonalPomodoro",
            targets: ["PersonalPomodoro"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "PersonalPomodoro",
            dependencies: [],
            path: "Sources/PersonalPomodoro"
        ),
        .testTarget(
            name: "PersonalPomodoroTests",
            dependencies: ["PersonalPomodoro"],
            path: "Tests/PersonalPomodoroTests"
        )
    ]
)
