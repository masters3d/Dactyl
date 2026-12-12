import KeyGeometry
import XCTest

final class TransformTests: XCTestCase {
    func testTranslationMovesPoint() {
        let point = TransformList().translate(2, 3, 4).apply(Vec3(1, 2, 3))

        XCTAssertEqual(point, Vec3(3, 5, 7))
    }

    func testRotationMovesPointAroundOrigin() {
        let point = TransformList().rotateZ(90).apply(Vec3(1, 0, 0))

        XCTAssertEqual(point.x, 0, accuracy: 0.0001)
        XCTAssertEqual(point.y, 1, accuracy: 0.0001)
        XCTAssertEqual(point.z, 0, accuracy: 0.0001)
    }
}
