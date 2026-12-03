load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_sony_camera(target, variant):
    tv = "{}_{}".format(target, variant)
    base_deps = []
    deps = []

    base_deps = [
            ":sony_camera_headers",
            "//vendor/sony/sm8850:all_headers",
        ]
    deps.extend([
        "//vendor/sony/sm8850-modules/qcom/opensource/camera-kernel:camera_headers",
        "//vendor/sony/sm8850-modules/qcom/opensource/camera-kernel:{}_camera".format(tv),
    ])
    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(tv)
    ddk_module(
        name = "{}_sony_camera".format(tv),
        out = "sony_camera.ko",
        srcs = [
            "sony_camera.c",
        ],
        deps = base_deps + deps,
        kernel_build = kernel_build,
    )
    pkg_files(
        name = "{}_sony_camera_dist".format(tv) + "_files",
        srcs = [":{}_sony_camera".format(tv)],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_sony_camera_dist".format(tv),
        srcs = [":" + "{}_sony_camera_dist".format(tv) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
