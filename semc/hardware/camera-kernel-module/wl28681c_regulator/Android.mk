LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_MODULE_DDK_BUILD  := true
LOCAL_SRC_FILES         := $(LOCAL_PATH)/wl28681c-regulator.c
LOCAL_MODULE            := wl28681c-regulator.ko
LOCAL_MODULE_TAGS       := optional
LOCAL_MODULE_PATH       := $(KERNEL_MODULES_OUT)
include $(DLKM_DIR)/Build_external_kernelmodule.mk
