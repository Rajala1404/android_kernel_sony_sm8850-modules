load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_modules(target, variant):
    kernel_build_variant = "{}_{}".format(target, variant)

    deps = ["//vendor/sony/sm8850:all_headers", "//vendor/sony/sm8850:{}/drivers/soc/qcom/smem".format(kernel_build_variant)]
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(kernel_build_variant)

    ddk_module(
        name = "{}_smem_mailbox".format(kernel_build_variant),
        kernel_build = kernel_build,
        deps = deps,
        srcs = [
            "smem-mailbox.c",
        ],
        hdrs = [
            "include/smem-mailbox.h",
        ],
        includes = [
            "include",
        ],
        out = "smem-mailbox.ko",
        visibility = ["//visibility:public"],
    )

    pkg_files(
        name = "{}_smem_mailbox_dist".format(kernel_build_variant) + "_files",
        srcs = [":{}_smem_mailbox".format(kernel_build_variant)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_smem_mailbox_dist".format(kernel_build_variant),
        srcs = [":" + "{}_smem_mailbox_dist".format(kernel_build_variant) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(kernel_build_variant),
    )
