// swift-tools-version:5.9
import PackageDescription

let package = Package(name: "ReactionSamplingPreflight", targets: [
    .target(name: "SceneEffects"),
    .testTarget(name: "SceneEffectsTests", dependencies: ["SceneEffects"]),
])
