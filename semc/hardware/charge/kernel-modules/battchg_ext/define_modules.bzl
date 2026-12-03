load(
    "//build/kernel/kleaf:kernel.bzl",
    "ddk_headers",
    "ddk_module",
    "kernel_module",
    "kernel_modules_install",
)
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_modules(target, variant):
    kernel_build_variant = "{}_{}".format(target, variant)

    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(kernel_build_variant)

    ddk_deps = [
            "//vendor/sony/sm8850:all_headers",
            "//vendor/sony/sm8850:{}/drivers/soc/qcom/qti_pmic_glink".format(kernel_build_variant),
            "//vendor/sony/sm8850:{}/kernel/fels/fels".format(kernel_build_variant),
            "//vendor/sony/sm8850:fels_headers",
            "//vendor/sony/sm8850:fels_uapi_headers",
        ]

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
        copts = ["-DFELS_IF_SUPPORTED"],
    )

    pkg_files(
        name = "{}_somc_battchg_ext_dist".format(kernel_build_variant) + "_files",
        srcs = [
            ":{}_somc_battchg_ext".format(kernel_build_variant),
        ],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_somc_battchg_ext_dist".format(kernel_build_variant),
        srcs = [":" + "{}_somc_battchg_ext_dist".format(kernel_build_variant) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
