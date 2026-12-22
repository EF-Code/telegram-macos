import XCTest
import Foundation
@testable import SceneEffects

final class ReactionBurstSamplingTests: XCTestCase {
    func testLinearTimingCurve() {
        for fraction in [CGFloat(0), 0.125, 0.25, 0.5, 0.75, 0.875, 1] {
            XCTAssertEqual(
                ReactionBurstPattern.timingValue(fraction, (0.167, 0.167, 0.833, 0.833)),
                fraction, accuracy: 1e-6
            )
        }
    }

    func testArcFractionUsesDistanceInsteadOfParameter() {
        let start = CGPoint(x: 0, y: 0)
        let end = CGPoint(x: 100, y: 0)
        for fraction in [CGFloat(0), 0.25, 0.5, 0.75, 1] {
            let sample = ReactionBurstPattern.pointAtArcFraction(fraction, start, start, start, end)
            XCTAssertEqual(sample.x, 100 * fraction, accuracy: 1e-6)
            XCTAssertEqual(sample.y, 0)
        }
    }

    func testCollapsedArcRemainsAtTheSinglePoint() {
        let point = CGPoint(x: -12, y: 34)
        for fraction in [CGFloat(0), 0.5, 1] {
            let sample = ReactionBurstPattern.pointAtArcFraction(fraction, point, point, point, point)
            XCTAssertEqual(sample.x, point.x, accuracy: 1e-10)
            XCTAssertEqual(sample.y, point.y, accuracy: 1e-10)
        }
    }

    func testFixedKeyframeAndSignedScale() {
        let sample = ReactionBurstPattern.sample(copy: 1, frame: 13)
        XCTAssertEqual(sample.position.x, 45.744 * 0.99, accuracy: 1e-6)
        XCTAssertEqual(sample.position.y, 148.649 * 0.99, accuracy: 1e-6)
        XCTAssertEqual(sample.scale.width, -0.14 * 0.99, accuracy: 1e-6)
        XCTAssertEqual(sample.scale.height, 0.14 * 0.99, accuracy: 1e-6)
        XCTAssertEqual(sample.opacity, 1)
    }

    func testFadeAndVisibilityBoundaries() {
        let before = ReactionBurstPattern.sample(copy: 0, frame: 2.999)
        let start = ReactionBurstPattern.sample(copy: 0, frame: 3)
        let hold = ReactionBurstPattern.sample(copy: 0, frame: 41)
        let fade = ReactionBurstPattern.sample(copy: 0, frame: 45)
        let end = ReactionBurstPattern.sample(copy: 0, frame: 46)
        XCTAssertEqual(before.opacity, 0)
        XCTAssertEqual(start.opacity, 1)
        XCTAssertEqual(hold.opacity, 1)
        XCTAssertGreaterThan(fade.opacity, 0)
        XCTAssertLessThan(fade.opacity, hold.opacity)
        XCTAssertEqual(end.opacity, 0)
    }

    func testEverySampleIsFiniteAtRenderingCadence() {
        XCTAssertEqual(ReactionBurstPattern.copyCount, 7)
        let frameStep = ReactionBurstPattern.frameRate / 120
        for copy in 0 ..< ReactionBurstPattern.copyCount {
            for frame in stride(from: CGFloat(0), through: ReactionBurstPattern.frameCount, by: frameStep) {
                let sample = ReactionBurstPattern.sample(copy: copy, frame: frame)
                XCTAssertTrue([sample.position.x, sample.position.y, sample.scale.width, sample.scale.height, sample.opacity].allSatisfy(\.isFinite))
                XCTAssertTrue((0 ... 1).contains(sample.opacity))
                XCTAssertGreaterThan(sample.scale.height, 0)
            }
        }
    }
}
