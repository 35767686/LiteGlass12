#import <UIKit/UIKit.h>

// Mevcut bulaniklifin USTUNE konan cam parlamasi + kenarlik katmani.
@interface LGGlassView : UIView
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) BOOL flat;          // kosesiz (dock gibi) yuzeyler
@property (nonatomic, assign) CGFloat intensity;  // 0..1.5
@property (nonatomic, strong) UIColor *fill;      // orijinal materyal gizlendiginde hafif zemin rengi
@end
