#import "include/YTRTruncationReproView.h"

#import <yoga/Yoga.h>

@interface YTRTruncationReproView ()
@property (nonatomic, readwrite) UILabel *label;
@property (nonatomic, readwrite) CGFloat measuredWidth;
@property (nonatomic, readwrite) CGFloat yogaWidth;
@end

// Measures the label, then nudges the width up to the next value whose
// scaled (@3x) size sits just inside the 0.0001 inexactEquals tolerance of a
// whole pixel (e.g. 54.666656 * 3 = 163.999968). This makes yoga classify
// the width as non-fractional (hasFractionalWidth == false), which is one of
// the two conditions for the bug. Real-world text measurement produces such
// values naturally (the original report measured exactly 54.666656); the
// nudge just makes the reproduction deterministic across fonts and OSes.
static YGSize YTRMeasureLabel(
    YGNodeConstRef node,
    float /*width*/,
    YGMeasureMode /*widthMode*/,
    float /*height*/,
    YGMeasureMode /*heightMode*/) {
  YTRTruncationReproView *view =
      (__bridge YTRTruncationReproView *)YGNodeGetContext(node);

  CGSize fitted = [view.label sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
  double wholePixels = ceil(fitted.width * 3.0);
  double measuredWidth = (wholePixels - 0.000032) / 3.0;
  view.measuredWidth = measuredWidth;

  return (YGSize){
      .width = (float)measuredWidth,
      .height = (float)ceil(fitted.height),
  };
}

@implementation YTRTruncationReproView

- (instancetype)initWithFrame:(CGRect)frame {
  self = [super initWithFrame:frame];
  if (self) {
    self.backgroundColor = UIColor.whiteColor;

    _label = [[UILabel alloc] init];
    _label.text = @"36.5°C";
    _label.font = [UIFont systemFontOfSize:14];
    _label.textColor = UIColor.blackColor;
    _label.lineBreakMode = NSLineBreakByTruncatingTail;
    // Visualize the frame yoga assigns to the label.
    _label.backgroundColor = [UIColor.systemYellowColor colorWithAlphaComponent:0.5];
    [self addSubview:_label];
  }
  return self;
}

- (void)applyYogaLayout {
  YGConfigRef config = YGConfigNew();
  YGConfigSetPointScaleFactor(config, 3.0f); // @3x display (iPhone 15 Pro)

  YGNodeRef root = YGNodeNewWithConfig(config);
  YGNodeStyleSetWidth(root, 393); // iPhone 15 Pro width in points
  YGNodeStyleSetHeight(root, 100);
  YGNodeStyleSetAlignItems(root, YGAlignFlexStart);
  // 163.666641: scaled left edge is 490.999923, which is *within* the 0.0001
  // tolerance of 491, so yoga snaps the left edge UP. The right edge
  // (left + width) scales to ~654.999891, which is *outside* the tolerance,
  // so the buggy force-floor pushes it DOWN to 654 — shrinking the node by a
  // full pixel below the measured width.
  YGNodeStyleSetPadding(root, YGEdgeLeft, (float)((491.0 - 0.000077) / 3.0));
  YGNodeStyleSetPadding(root, YGEdgeTop, 40);

  YGNodeRef textNode = YGNodeNewWithConfig(config);
  YGNodeSetContext(textNode, (__bridge void *)self);
  YGNodeSetMeasureFunc(textNode, YTRMeasureLabel);
  YGNodeInsertChild(root, textNode, 0);

  YGNodeCalculateLayout(root, YGUndefined, YGUndefined, YGDirectionLTR);

  self.yogaWidth = YGNodeLayoutGetWidth(textNode);
  self.label.frame = CGRectMake(
      YGNodeLayoutGetLeft(textNode),
      YGNodeLayoutGetTop(textNode),
      YGNodeLayoutGetWidth(textNode),
      YGNodeLayoutGetHeight(textNode));

  YGNodeFreeRecursive(root);
  YGConfigFree(config);
}

@end
