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

    kernel_build = select({
        "//build/kernel/kleaf:socrepo_true": "//vendor/sony/sm8850:{}_base_kernel".format(kernel_build_variant),
        "//build/kernel/kleaf:socrepo_false": "//msm-kernel:{}".format(kernel_build_variant),
    })

    ddk_deps = select({
        "//build/kernel/kleaf:socrepo_true":[
            "//vendor/sony/sm8850:all_headers",
            "//vendor/sony/sm8850:{}/drivers/soc/qcom/qti_pmic_glink".format(kernel_build_variant),
        ],
        "//build/kernel/kleaf:socrepo_false": ["//msm-kernel:all_headers"],
    })

    ddk_module(
        name = "{}_somc_battchg_ext".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = ddk_deps,
        srcs = [
             "pmic-voter.c",
	     "somc_battchg_ext_main.c",
             "pmic-voter.h",
             "somc_battchg_ext.h",
        ],
        out = "somc_battchg_ext.ko",
    )

    copy_to_dist_dir(
        name = "{}_somc_battchg_ext_dist".format(kernel_build_variant),
        data = [
            ":{}_somc_battchg_ext".format(kernel_build_variant),
        ],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )
