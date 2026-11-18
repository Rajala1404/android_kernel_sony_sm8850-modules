load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

load(
    "//build/kernel/kleaf:kernel.bzl",
    "ddk_headers",
    "ddk_module",
    "kernel_module",
    "kernel_modules_install",
)

def define_modules(target, variant):
    kernel_build_variant = "{}_{}".format(target, variant)

    deps = select({
        "//build/kernel/kleaf:socrepo_true": ["//vendor/sony/pdx267:all_headers"],
        "//build/kernel/kleaf:socrepo_false": ["//msm-kernel:all_headers"],
    }) + [
        "//vendor/sony/pdx267:{}/drivers/soc/qcom/qti_pmic_glink".format(kernel_build_variant),
    ]

    kernel_build = select({
        "//build/kernel/kleaf:socrepo_true": "//vendor/sony/pdx267:{}_base_kernel".format(kernel_build_variant),
        "//build/kernel/kleaf:socrepo_false": "//msm-kernel:{}".format(kernel_build_variant),
    })

    ddk_module(
        name = "{}_somc_battman_dbg".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = deps,
        srcs = [
             "somc_battman_dbg.c",
             "somc_battman_dbg.h",
             "somc_battman_reg.h",
        ],
        out = "somc_battman_dbg.ko",
    )

    copy_to_dist_dir(
        name = "{}_somc_battman_dbg_dist".format(kernel_build_variant),
        data = [
            ":{}_somc_battman_dbg".format(kernel_build_variant),
        ],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )
