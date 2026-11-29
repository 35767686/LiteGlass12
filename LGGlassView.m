#import "LGGlassView.h"

@interface LGGlassView ()
@property (nonatomic, strong) UIVisualEffectView *blur;
@property (nonatomic, strong) UIView *tint;
@property (nonatomic, strong) CAGradientLayer *specular;   // üstten gelen parlama
@property (nonatomic, strong) CAGradientLayer *rim;        // degrade kenarlık
@property (nonatomic, strong) CAShapeLayer *rimMask;
@end

@implementation LGGlassView

- (instancetype)initWithCornerRadius:(CGFloat)radius {
    if ((self = [super initWithFrame:CGRectZero])) {
        _cornerRadius = radius;
        self.userInteractionEnabled = NO;
        self.clipsToBounds = NO;

        // Gölge (cam yüzeyin altında yumuşak derinlik)
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.18;
        self.layer.shadowRadius = 14;
        self.layer.shadowOffset = CGSizeMake(0, 6);

        // 1) Bulanıklık
        _blur = [[UIVisualEffectView alloc] initWithEffect:
                 [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight]];
        _blur.clipsToBounds = YES;
        [self addSubview:_blur];

        // 2) Hafif beyaz ton
        _tint = [UIView new];
        _tint.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
        [_blur.contentView addSubview:_tint];

        // 3) Üstte parlama (specular highlight)
        _specular = [CAGradientLayer layer];
        _specular.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.35].CGColor,
                             (id)[UIColor colorWithWhite:1 alpha:0.05].CGColor,
                             (id)[UIColor colorWithWhite:1 alpha:0.0].CGColor];
        _specular.locations = @[@0, @0.45, @1];
        _specular.startPoint = CGPointMake(0.5, 0);
        _specular.endPoint = CGPointMake(0.5, 1);
        [_blur.contentView.layer addSublayer:_specular];

        // 4) Degrade kenarlık (sol-üst parlak, sağ-alt soluk)
        _rim = [CAGradientLayer layer];
        _rim.colors = @[(id)[UIColor colorWithWhite:1 alpha:0.9].CGColor,
                        (id)[UIColor colorWithWhite:1 alpha:0.15].CGColor,
                        (id)[UIColor colorWithWhite:1 alpha:0.55].CGColor];
        _rim.startPoint = CGPointMake(0, 0);
        _rim.endPoint = CGPointMake(1, 1);
        _rimMask = [CAShapeLayer layer];
        _rimMask.fillColor = [UIColor clearColor].CGColor;
        _rimMask.strokeColor = [UIColor blackColor].CGColor;
        _rimMask.lineWidth = 1.2;
        _rim.mask = _rimMask;
        [self.layer addSublayer:_rim];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect b = self.bounds;
    CGFloat r = MIN(self.cornerRadius, MIN(b.size.width, b.size.height) / 2.0);

    _blur.frame = b;
    _blur.layer.cornerRadius = r;
    _tint.frame = b;

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _specular.frame = b;
    _specular.cornerRadius = r;
    _rim.frame = b;
    _rimMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(b, 0.6, 0.6)
                                               cornerRadius:r].CGPath;
    self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:b cornerRadius:r].CGPath;
    [CATransaction commit];
}

@end
