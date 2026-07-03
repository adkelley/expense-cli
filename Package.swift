// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "expense",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.7.0")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "ExpenseOCR"
        ),
        .target(
            name: "ExpenseCLI",
            dependencies: ["ExpenseOCR"]
        ),
        .executableTarget(
            name: "expense",
            dependencies: [
                "ExpenseCLI",
                "ExpenseOCR",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
        ),
        .testTarget(
            name: "expenseTests",
            dependencies: ["ExpenseCLI", "ExpenseOCR"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
