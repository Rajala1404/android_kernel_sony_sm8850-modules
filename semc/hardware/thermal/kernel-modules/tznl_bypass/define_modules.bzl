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

    deps = ["//vendor/sony/sm8850:all_headers"]

    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(kernel_build_variant)

    ddk_module(
        name = "{}_tznl_bypass".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = deps,
        srcs = [
             "netlink.c",
             "netlink.h",
             "thermal_zone.c",
             "thermal_zone.h",
             "tznl_bypass.h",
             "tznl_bypass_main.c",
        ],
        out = "tznl_bypass.ko",
    )

    pkg_files(
        name = "{}_tznl_bypass_dist".format(kernel_build_variant) + "_files",
        srcs = [
            ":{}_tznl_bypass".format(kernel_build_variant),
        ],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_tznl_bypass_dist".format(kernel_build_variant),
        srcs = [":" + "{}_tznl_bypass_dist".format(kernel_build_variant) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
