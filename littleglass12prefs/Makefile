TARGET := iphone:clang:latest:12.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LittleGlass12Prefs
LittleGlass12Prefs_FILES = RootListController.m
LittleGlass12Prefs_FRAMEWORKS = UIKit
# Yeni SDK'larda 'Preferences' ozel framework'u yok; semboller calisirken Ayarlar uygulamasindan cozulur
LittleGlass12Prefs_LDFLAGS = -undefined dynamic_lookup
LittleGlass12Prefs_INSTALL_PATH = /Library/PreferenceBundles
LittleGlass12Prefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
