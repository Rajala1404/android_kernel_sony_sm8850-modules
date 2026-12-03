load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("//vendor/sony/sm8850-modules/qcom/opensource/mm-drivers:target_variants.bzl", "get_all_variants")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def _define_module(target, variant):
    tv = "{}_{}".format(target, variant)

    deps = [
            "//vendor/sony/sm8850:all_headers",
            "//vendor/sony/sm8850:{}/drivers/remoteproc/rproc_qcom_common".format(tv),
            "//vendor/sony/sm8850:{}/drivers/remoteproc/qcom_q6v5_pas".format(tv),
            "//vendor/sony/sm8850:{}/drivers/virt/gunyah/gh_dbl".format(tv),
            "//vendor/sony/sm8850:{}/drivers/virt/gunyah/gh_rm_drv".format(tv),
            "//vendor/sony/sm8850:{}/drivers/firmware/qcom/qcom-scm".format(tv),
            "//vendor/sony/sm8850:{}/drivers/soc/qcom/hab/msm_hab".format(tv),
        ]
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(tv)

    if target in ["pineapple"]:
        target_config = "defconfig"
    else:
        target_config = "{}_defconfig".format(target)

    ddk_module(
        name = "{}_msm_hw_fence".format(tv),
        srcs = [
            "src/hw_fence_drv_debug.c",
            "src/hw_fence_drv_ipc.c",
            "src/hw_fence_drv_priv.c",
            "src/hw_fence_drv_utils.c",
            "src/msm_hw_fence.c",
        ],
        out = "msm_hw_fence.ko",
        defconfig = target_config,
        kconfig = "Kconfig",
        conditional_srcs = {
            "CONFIG_DEBUG_FS": {
                True: ["src/hw_fence_ioctl.c"],
            },
            "CONFIG_QTI_HW_FENCE_USE_SYNX": {
                True: [
                    "src/msm_hw_fence_synx_translation.c",
                    "src/hw_fence_drv_interop.c",
                ],
            },
            "CONFIG_MSM_HAB" : {
                True: ["src/hw_fence_drv_virtio.c"],
            }
        },
        deps = deps + [
            "//vendor/sony/sm8850-modules/qcom/opensource/synx-kernel:synx_headers",
            "//vendor/sony/sm8850-modules/qcom/opensource/mm-drivers:mm_drivers_headers",
        ],
        kernel_build = kernel_build,
    )

    pkg_files(
        name = "{}_msm_hw_fence_dist".format(tv) + "_files",
        srcs = [":{}_msm_hw_fence".format(tv)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_msm_hw_fence_dist".format(tv),
        srcs = [":" + "{}_msm_hw_fence_dist".format(tv) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules".format(target),
    )

def define_hw_fence():
    for (t, v) in get_all_variants():
        _define_module(t, v)
