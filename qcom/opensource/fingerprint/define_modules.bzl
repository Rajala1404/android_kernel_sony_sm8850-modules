load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_basic_modules(targets, variants):
    for t in targets:
        for v in variants:
            define_modules(t, v)

def define_modules(target, variant):
    tv = "{}_{}".format(target, variant)
    rule_base = "{}_qbt_handler".format(tv)

    ddk_deps = ["//vendor/sony/sm8850:all_headers"]
    base_kernel = "//vendor/sony/sm8850:{}_base_kernel".format(tv)

    ddk_module(
        name = rule_base,
        out = "qbt_handler.ko",
        deps = ddk_deps,
        srcs = [
            "qbt_handler.c",
            "qbt_handler.h"
        ],
        includes = ["include/linux"],
        kernel_build = base_kernel,
        visibility = ["//visibility:public"]
    )

    pkg_files(
        name = "{}_dist".format(rule_base) + "_files",
        srcs = [":{}".format(rule_base)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_dist".format(rule_base),
        srcs = [":" + "{}_dist".format(rule_base) + "_files"],
        destdir = "../out/target/product/{}/dlkm/lib/modules/".format(target),
    )
