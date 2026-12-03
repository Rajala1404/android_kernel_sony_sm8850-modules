load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_shs(target, variant):
    kernel_build_variant = "{}_{}".format(target, variant)
    include_base = "../../../{}".format(native.package_name())

    deps_shs = [
		"//vendor/sony/sm8850:all_headers",
		"//vendor/sony/sm8850:{}/kernel/sched/walt/sched-walt".format(kernel_build_variant),
	]

    kernel_build = "//vendor/sony/sm8850:{}_base_kernel".format(kernel_build_variant)


    ddk_module(
        name = "{}_shs".format(kernel_build_variant),
        out = "rmnet_shs.ko",
        srcs = [
            "rmnet_shs.h",
            "rmnet_shs_common.c",
            "rmnet_shs_common.h",
            "rmnet_shs_config.c",
            "rmnet_shs_config.h",
            "rmnet_shs_freq.c",
            "rmnet_shs_freq.h",
            "rmnet_shs_ll.c",
            "rmnet_shs_ll.h",
            "rmnet_shs_main.c",
            "rmnet_shs_modules.c",
            "rmnet_shs_modules.h",
            "rmnet_shs_wq.c",
            "rmnet_shs_wq.h",
            "rmnet_shs_wq_genl.c",
            "rmnet_shs_wq_genl.h",
            "rmnet_shs_wq_mem.c",
            "rmnet_shs_wq_mem.h",
        ],
	kernel_build = kernel_build,
	deps = deps_shs + [
		":include_headers",
		"//vendor/sony/sm8850-modules/qcom/opensource/datarmnet:{}_rmnet_core".format(kernel_build_variant),
		"//vendor/sony/sm8850-modules/qcom/opensource/datarmnet:rmnet_core_headers",
        ],
        copts = ["-Wno-misleading-indentation"],
        visibility = ["//vendor/sony/sm8850:__pkg__"],
    )

    pkg_files(
        name = "{}_datarment-ext_dist".format(kernel_build_variant) + "_files",
        srcs = [
            ":{}_shs".format(kernel_build_variant),
        ],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "{}_datarment-ext_dist".format(kernel_build_variant),
        srcs = [":" + "{}_datarment-ext_dist".format(kernel_build_variant) + "_files"],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
