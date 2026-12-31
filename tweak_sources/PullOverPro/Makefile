# Reference only: jinsb does not build this with Theos. It is compiled into the app by
# tools/add_tweak.sh (Logos + clang -> arm64e assembly in jinsb/Tweaks/PullOverPro/).
# This Makefile records the file list and flags used for that.
ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PullOverPro
PullOverPro_FILES = Tweak.xm ContextHostManager.mm BaseScrollView.m POApplicationHelper.m POHandle.m PullOverViewController.m PullOverWindow.m QuickSwitchTableView.m QuickSwitchTableViewCell.m
PullOverPro_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-variable -Wno-objc-property-no-attribute -Wno-incomplete-implementation
PullOverPro_FRAMEWORKS = UIKit QuartzCore
# FrontBoard is not linked here: ContextInterfaces.h declares the FBScene interfaces itself.

include $(THEOS_MAKE_PATH)/tweak.mk
