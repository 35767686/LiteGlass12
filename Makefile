TARGET := iphone:clang:latest:12.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidGlass
LiquidGlass_FILES = Tweak.xm LGGlassView.m LGMetalGlassView.m LGEngine.m LGPrefs.m
LiquidGlass_FRAMEWORKS = UIKit QuartzCore Metal CoreGraphics
LiquidGlass_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += liquidglassprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
