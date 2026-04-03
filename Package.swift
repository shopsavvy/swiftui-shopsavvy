// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ShopSavvyUI",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10)
    ],
    products: [
        .library(
            name: "ShopSavvyUI",
            targets: ["ShopSavvyUI"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/shopsavvy/sdk-swift.git", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "ShopSavvyUI",
            dependencies: [
                .product(name: "ShopSavvySDK", package: "sdk-swift"),
            ]
        ),
        .testTarget(
            name: "ShopSavvyUITests",
            dependencies: ["ShopSavvyUI"]
        ),
    ]
)
