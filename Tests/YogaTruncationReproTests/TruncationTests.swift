import SnapshotTesting
import XCTest
import YogaTruncationRepro

/// Reproduces https://github.com/react/yoga/pull/1975 on an iPhone 15 Pro
/// simulator (@3x). Both tests fail on current yoga main and pass with the
/// fix applied (see the dependency note in Package.swift).
final class TruncationTests: XCTestCase {

  @MainActor
  func testYogaWidthCoversMeasuredWidth() {
    let view = makeLaidOutView()

    XCTAssertGreaterThanOrEqual(
      view.yogaWidth, view.measuredWidth,
      """
      yoga assigned the text node a width smaller than what its measure \
      function returned, so the label renders with an ellipsis.
      """
    )
  }

  @MainActor
  func testRendering() {
    let view = makeLaidOutView()

    // Reference snapshot shows the correct (non-truncated) rendering, so a
    // failure diff visualizes the bug.
    assertSnapshot(
      of: view,
      as: .image(traits: UITraitCollection(displayScale: 3))
    )
  }

  @MainActor
  private func makeLaidOutView() -> YTRTruncationReproView {
    let view = YTRTruncationReproView(
      frame: CGRect(x: 0, y: 0, width: 393, height: 100)
    )
    view.applyYogaLayout()
    return view
  }
}
