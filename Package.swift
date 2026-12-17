// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "republica-dominicana-cedula-de-identidad-y-electoral-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral", targets: ["PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral"]),
    ],
    targets: [
        .target(name: "PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral", path: "implementations/swift/Sources/PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral"),
        .testTarget(name: "PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoralTests", dependencies: ["PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral"], path: "implementations/swift/Tests/PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoralTests"),
    ]
)
