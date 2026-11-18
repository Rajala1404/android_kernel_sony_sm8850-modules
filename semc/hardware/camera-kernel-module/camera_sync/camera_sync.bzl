load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_camera_sync_module(target, variant):
    tv = "{}_{}".format(target, variant)

    base_deps = select({
        "//build/kernel/kleaf:socrepo_true": [
            "//vendor/sony/pdx267:all_headers",
        ],
        "//build/kernel/kleaf:socrepo_false": [
            "//msm-kernel:all_headers",
        ],
    })
    kernel_build = select({
        "//build/kernel/kleaf:socrepo_true": "//vendor/sony/pdx267:{}_base_kernel".format(tv),
        "//build/kernel/kleaf:socrepo_false": "//msm-kernel:{}".format(tv),
    })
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
    copy_to_dist_dir(
        name = "{}_camera_sync_dist".format(tv),
        data = [":{}_camera_sync".format(tv)],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )