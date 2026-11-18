load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_wl28681c_regulator_module(target, variant):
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
        name = "{}_wl28681c-regulator".format(tv),
        out = "wl28681c-regulator.ko",
        srcs = [
            "wl28681c-regulator.c",
        ],
        deps = base_deps,
        kernel_build = kernel_build,
    )
    copy_to_dist_dir(
        name = "{}_wl28681c-regulator_dist".format(tv),
        data = [":{}_wl28681c-regulator".format(tv)],
        dist_dir = "out/target/product/{}/dlkm/lib/modules/".format(target),
        flat = True,
        wipe_dist_dir = False,
        allow_duplicate_filenames = False,
        mode_overrides = {"**/*": "644"},
    )