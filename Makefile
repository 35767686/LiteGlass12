TARGET := iphone:clang:latest:9.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidGlass
LiquidGlass_FILES = Tweak.xm LGGlassView.m
LiquidGlass_FRAMEWORKS = UIKit QuartzCore
LiquidGlass_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
