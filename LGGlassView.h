#import <UIKit/UIKit.h>

// Mevcut bulanıklığın ÜSTÜNE konan cam parlaması + kenarlık katmanı.
// Kendi blur'ü yoktur, bu yüzden altındaki sistem/dark mode görünümü korunur.
@interface LGGlassView : UIView
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) BOOL flat;   // köşesiz (dock gibi) yüzeyler için
@end
