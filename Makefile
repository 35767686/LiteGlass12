ARCHS = arm64
TARGET = iphone:clang:12.0:12.0
THEOS_PACKAGE_SCHEME = rootless
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiteGlass12
LiteGlass12_FILES = Tweak.xm
LiteGlass12_CFLAGS = -fobjc-arc
LiteGlass12_FRAMEWORKS = UIKit
LiteGlass12_INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/tweak.mk
