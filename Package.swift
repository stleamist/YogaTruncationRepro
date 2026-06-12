// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "YogaTruncationRepro",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "YogaTruncationRepro", targets: ["YogaTruncationRepro"])
  ],
  dependencies: [
    // Pinned to yoga main (still affected by the bug).
    // To verify the fix from https://github.com/react/yoga/pull/1975, swap this for:
    // .package(url: "https://github.com/stleamist/yoga.git", revision: "c126a0078a179c76c2a7d09af45dcc9636b4a8ae"),
    .package(url: "https://github.com/react/yoga.git", revision: "f6206ec3538bf1e344c3b8094d394bbeba8531f1"),
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.17.0"),
  ],
  targets: [
    .target(
      name: "YogaTruncationRepro",
      dependencies: [
        .product(name: "yoga", package: "yoga")
      ]
    ),
    .testTarget(
      name: "YogaTruncationReproTests",
      dependencies: [
        "YogaTruncationRepro",
        .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
      ]
    ),
  ],
  cxxLanguageStandard: .gnucxx20
)
