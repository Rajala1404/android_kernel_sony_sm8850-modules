load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_modules(target, variant):
    tv = "{}_{}".format(target, variant)
    copts = []
    deps = []
    deps = [
            "//vendor/sony/sm8850:all_headers",
            "//vendor/sony/sm8850:{}/drivers/pinctrl/qcom/pinctrl-msm".format(tv),
            "//vendor/sony/sm8850:{}/kernel/trace/qcom_ipc_logging".format(tv),
        ]
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(tv)
    if target == "sun":
        deps += ["//vendor/sony/sm8850:{}/drivers/misc/qseecom_proxy".format(tv)]
    if target == "sun":
        copts.append("-DNFC_SECURE_PERIPHERAL_ENABLED")
        deps += [
            "//vendor/sony/sm8850-modules/qcom/opensource/securemsm-kernel:smcinvoke_kernel_headers",
            "//vendor/sony/sm8850-modules/qcom/opensource/securemsm-kernel:{}_smcinvoke_dlkm".format(tv),
        ]

    if target == "parrot":
        copts.append("-DNFC_CLK_REQ_GPIO_WAKEUP")

    if target == "canoe":
        copts.append("-DNFC_SECURE_PERIPHERAL_ENABLED")
        deps += [
            "//vendor/sony/sm8850-modules/qcom/opensource/securemsm-kernel:smcinvoke_kernel_headers",
            "//vendor/sony/sm8850-modules/qcom/opensource/securemsm-kernel:{}_smcinvoke_dlkm".format(tv),
        ]

    if target == "chora":
        copts.append("-DCONFIG_NFC_BOB1")

    if target == "malabar":
        copts.append("-DCONFIG_NFC_BOB1")

    ddk_module(
        name = "{}_nxp-nci".format(tv),
        out = "nxp-nci.ko",
        srcs = [
            "nfc/common.c",
            "nfc/common_nxp.c",
            "nfc/common_qcom.c",
            "nfc/ese_cold_reset.c",
            "nfc/i2c_drv.c",
            "nfc/common.h",
            "nfc/common_nxp.h",
            "nfc/ese_cold_reset.h",
            "nfc/i2c_drv.h",
        ],
        hdrs = [
            "include/uapi/linux/nfc/nfcinfo.h",
            "include/uapi/linux/nfc/sn_uapi.h",
        ],
        includes = [".", "linux", "nfc", "include/uapi/linux/nfc"],
        copts = copts,
        deps = deps,
        kernel_build = kernel_build,
        visibility = ["//visibility:public"],
    )

    pkg_files(
        name = "{}_nxp-nci_dist".format(tv) + "_files",
        srcs = [":{}_nxp-nci".format(tv)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_nxp-nci_dist".format(tv),
        srcs = [":" + "{}_nxp-nci_dist".format(tv) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
