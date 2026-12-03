load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_wl28681c_regulator_module(target, variant):
    tv = "{}_{}".format(target, variant)

    base_deps = [
            "//vendor/sony/sm8850:all_headers",
        ]
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(tv)
    ddk_module(
        name = "{}_wl28681c-regulator".format(tv),
        out = "wl28681c-regulator.ko",
        srcs = [
            "wl28681c-regulator.c",
        ],
        deps = base_deps,
        kernel_build = kernel_build,
    )
    pkg_files(
        name = "{}_wl28681c-regulator_dist".format(tv) + "_files",
        srcs = [":{}_wl28681c-regulator".format(tv)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_wl28681c-regulator_dist".format(tv),
        srcs = [":" + "{}_wl28681c-regulator_dist".format(tv) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )