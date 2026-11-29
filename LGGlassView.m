#import "LGGlassView.h"

@implementation LGGlassView {
    CAGradientLayer *_spec;
    CAGradientLayer *_rim;
    CAShapeLayer *_rimMask;
    CAGradientLayer *_hair;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = [UIColor clearColor];
        self.layer.masksToBounds = YES;

        // Üstten gelen parlama
        _spec = [CAGradientLayer layer];
        _spec.startPoint = CGPointMake(0.5, 0);
        _spec.endPoint = CGPointMake(0.5, 1);
        [self.layer addSublayer:_spec];

        // Degrade kenarlık (sol-üst parlak, sağ-alt soluk)
        _rim = [CAGradientLayer layer];
        _rim.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.85].CGColor,
                        (id)[UIColor colorWithWhite:1 alpha:0.12].CGColor,
                        (id)[UIColor colorWithWhite:1 alpha:0.50].CGColor];
        _rim.startPoint = CGPointMake(0, 0);
        _rim.endPoint = CGPointMake(1, 1);
        _rimMask = [CAShapeLayer layer];
        _rimMask.fillColor = [UIColor clearColor].CGColor;
        _rimMask.strokeColor = [UIColor blackColor].CGColor;
        _rimMask.lineWidth = 1.2;
        _rim.mask = _rimMask;
        [self.layer addSublayer:_rim];

        // Dock gibi düz yüzeyler için üst kenar çizgisi
        _hair = [CAGradientLayer layer];
        _hair.startPoint = CGPointMake(0, 0.5);
        _hair.endPoint = CGPointMake(1, 0.5);
        _hair.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.0].CGColor,
                         (id)[UIColor colorWithWhite:1 alpha:0.55].CGColor,
                         (id)[UIColor colorWithWhite:1 alpha:0.0].CGColor];
        _hair.locations = @[@0, @0.5, @1];
        [self.layer addSublayer:_hair];
    }
    return self;
}

- (void)setFlat:(BOOL)flat {
    if (_flat != flat) { _flat = flat; [self setNeedsLayout]; }
}

- (void)setCornerRadius:(CGFloat)r {
    if (_cornerRadius != r) { _cornerRadius = r; [self setNeedsLayout]; }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect b = self.bounds;
    CGFloat w = b.size.width, h = b.size.height;
    CGFloat r = _flat ? 0 : MIN(_cornerRadius, MIN(w, h) / 2.0);

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.layer.cornerRadius = r;

    if (_flat) {
        _spec.frame = CGRectMake(0, 0, w, MIN(h * 0.6, 48));
        _spec.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.16].CGColor,
                         (id)[UIColor colorWithWhite:1 alpha:0.0].CGColor];
        _spec.locations = nil;
        _hair.hidden = NO;
        _hair.frame = CGRectMake(0, 0, w, 1);
        _rim.hidden = YES;
    } else {
        _spec.frame = CGRectMake(0, 0, w, h * 0.6);
        _spec.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.28].CGColor,
                         (id)[UIColor colorWithWhite:1 alpha:0.07].CGColor,
                         (id)[UIColor colorWithWhite:1 alpha:0.0].CGColor];
        _spec.locations = @[@0, @0.5, @1];
        _hair.hidden = YES;
        _rim.hidden = NO;
        _rim.frame = b;
        _rimMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(b, 0.6, 0.6)
                                                   cornerRadius:r].CGPath;
    }
    [CATransaction commit];
}

@end
