TARGET := iphone:clang:15.6:15.0
export ARCHS = arm64 arm64e
export PREFIX = $(THEOS)/toolchain/Xcode16.xctoolchain/usr/bin/

INSTALL_TARGET_PROCESSES = Instagram

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = IGAdBlock

IGAdBlock_FILES = Tweak.x
IGAdBlock_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
