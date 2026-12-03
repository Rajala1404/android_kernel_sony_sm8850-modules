load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_camera_sync_module(target, variant):
    tv = "{}_{}".format(target, variant)

    base_deps = [
            "//vendor/sony/sm8850:all_headers",
        ]
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(tv)
    ddk_module(
        name = "{}_camera_sync".format(tv),
        out = "camera_sync.ko",
        srcs = [
            "camera_sync.c",
            "camera_sync.h",
        ],
        deps = base_deps,
        kernel_build = kernel_build,
    )
    pkg_files(
        name = "{}_camera_sync_dist".format(tv) + "_files",
        srcs = [":{}_camera_sync".format(tv)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_camera_sync_dist".format(tv),
        srcs = [":" + "{}_camera_sync_dist".format(tv) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )