TARGET := iphone:clang:latest:12.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LiquidGlassPrefs
LiquidGlassPrefs_FILES = RootListController.m
LiquidGlassPrefs_FRAMEWORKS = UIKit
# Yeni SDK'larda 'Preferences' ozel framework'u yok; semboller calisirken Ayarlar uygulamasindan cozulur
LiquidGlassPrefs_LDFLAGS = -undefined dynamic_lookup
LiquidGlassPrefs_INSTALL_PATH = /Library/PreferenceBundles
LiquidGlassPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
