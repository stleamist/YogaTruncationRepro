/*
 * Minimal reproduction of a yoga pixel-grid rounding bug that truncates text.
 * See https://github.com/react/yoga/pull/1975
 */

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A 393pt-wide view (iPhone 15 Pro) that lays out a single UILabel with the
/// yoga C API on a @3x pixel grid, at an offset that triggers asymmetric
/// rounding of the node's left and right edges.
@interface YTRTruncationReproView : UIView

@property (nonatomic, readonly) UILabel *label;

/// Width returned by the yoga measure function (what the text needs).
@property (nonatomic, readonly) CGFloat measuredWidth;

/// Width yoga assigned to the node after pixel-grid rounding.
@property (nonatomic, readonly) CGFloat yogaWidth;

/// Builds the yoga node tree, calculates layout, and applies the result to
/// the label's frame.
- (void)applyYogaLayout;

@end

NS_ASSUME_NONNULL_END
