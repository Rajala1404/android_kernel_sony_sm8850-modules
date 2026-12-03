load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_sony_camera(target, variant):
    tv = "{}_{}".format(target, variant)
    base_deps = []
    deps = []

    base_deps = select({
        "//build/kernel/kleaf:socrepo_true": [
            ":sony_camera_headers",
            "//vendor/sony/sm8850:all_headers",
        ],
        "//build/kernel/kleaf:socrepo_false": [
            ":sony_camera_headers",
            "//msm-kernel:all_headers",
        ],
    })
    deps.extend([
        "//vendor/sony/sm8850-modules/qcom/opensource/camera-kernel:camera_headers",
        "//vendor/sony/sm8850-modules/qcom/opensource/camera-kernel:{}_camera".format(tv),
    ])
    kernel_build = select({
        "//build/kernel/kleaf:socrepo_true": "//vendor/sony/sm8850:{}_base_kernel".format(tv),
        "//build/kernel/kleaf:socrepo_false": "//msm-kernel:{}".format(tv),
    })
    ddk_module(
        name = "{}_sony_camera".format(tv),
        out = "sony_camera.ko",
        srcs = [
            "sony_camera.c",
        ],
        deps = base_deps + deps,
        kernel_build = kernel_build,
    )
    copy_to_dist_dir(
        name = "{}_sony_camera_dist".format(tv),
        data = [":{}_sony_camera".format(tv)],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )
