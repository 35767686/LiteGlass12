TARGET := iphone:clang:latest:12.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LiquidGlassPrefs
LiquidGlassPrefs_FILES = RootListController.m
LiquidGlassPrefs_FRAMEWORKS = UIKit
LiquidGlassPrefs_PRIVATE_FRAMEWORKS = Preferences
LiquidGlassPrefs_INSTALL_PATH = /Library/PreferenceBundles
LiquidGlassPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
