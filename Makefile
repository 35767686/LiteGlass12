TARGET := iphone:clang:latest:12.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LittleGlass12
LittleGlass12_FILES = Tweak.xm LGGlassView.m LGMetalGlassView.m LGEngine.m LGPrefs.m
LittleGlass12_FRAMEWORKS = UIKit QuartzCore Metal CoreGraphics
LittleGlass12_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += littleglass12prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
