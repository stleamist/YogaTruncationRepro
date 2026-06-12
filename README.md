# YogaTruncationRepro

Minimal iOS reproduction of a [yoga](https://github.com/react/yoga) pixel-grid
rounding bug that truncates text, fixed by
[react/yoga#1975](https://github.com/react/yoga/pull/1975).

A single `UILabel` is laid out with the **yoga C API only** (no wrapper
libraries) on a @3x pixel grid, at an offset where the node's left and right
edges round in opposite directions. Yoga assigns the label a width exactly one
pixel smaller than what its measure function returned, so the text renders
with an ellipsis.

| yoga `main` (`f6206ec3`) | with the fix (#1975) |
|---|---|
| ![before](artifacts/before-yoga-main.png) | ![after](artifacts/after-yoga-fixed.png) |

## Running

```bash
xcodebuild test -scheme YogaTruncationRepro \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=18.0'
```

Any iOS simulator works — the view pins its own size (393pt) and scale (@3x).

On current yoga `main`, **both tests fail**:

- `testYogaWidthCoversMeasuredWidth` — yoga returns `45.0` for a node whose
  measure function returned `45.333…` (one full pixel short at @3x).
- `testRendering` — the committed reference snapshot shows the correct
  rendering, so the failure diff visualizes the truncation.

To verify the fix, swap the yoga dependency in `Package.swift` for the
commented-out fork revision and re-run: both tests pass.

## How the trigger works

`roundLayoutResultsToPixelGrid()` decides per-node whether to force-ceil or
force-floor the trailing edge based on whether the scaled dimension is close
to a whole pixel (`inexactEquals`, tolerance 0.0001). The tolerance can apply
asymmetrically to the two edges of the same node:

| value | × 3 | distance from whole px | within tolerance? | result |
|---|---|---|---|---|
| left edge `163.666641` | `490.999923` | `0.000077` | yes | snaps **up** to 491 |
| width (measure) | `N − 0.000032` | `0.000032` | yes → `hasFractionalWidth = false` | `forceFloor` enabled |
| right edge | `~(491+N) − 0.000109` | `0.000109` | **no** | floored **down** |

Final width = measured width − 1px → the label truncates.

The measure function measures the real label, then nudges the width up to the
next value whose scaled size sits just inside the tolerance — the same shape
of value that real text measurement produces naturally (the original
real-world report measured exactly `54.666656`). This only makes the
reproduction deterministic across fonts and OS versions.
