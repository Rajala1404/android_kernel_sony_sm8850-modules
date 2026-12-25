# Sony SM8850 kernel modules (pdx267)

External kernel modules for the Sony Xperia 1 VIII (pdx267, SM8850
"canoe"), built with Kleaf/DDK against the platform in `vendor/sony/sm8850`.

| | |
| --- | --- |
| Source | Sony's 73.1.A.2.74 source archive, as published in [exstrim401/android_kernel_sony_pdx267-modules](https://github.com/exstrim401/android_kernel_sony_pdx267-modules). WLAN and `wonder` come from public sources that exstrim401 adapted to this release |
| Workspace path | `kernel/platform/kernel-6.12/vendor/sony/sm8850-modules` |

## Contents

| Directory | Contents |
| --- | --- |
| `qcom/opensource` | Qualcomm techpacks: audio, display, camera, video, graphics, EVA, data, IPA, securemsm, SPU, synx, touch, BT, WLAN platform and qcacld-3.0 |
| `semc` | Sony modules: camera (`sony_camera`, `camera_sync`, `wl28681c_regulator`), charger extension, thermal bypass and ramdump helpers |
| `nxp/opensource/driver` | NXP NFC (`nxp-nci`) |
| `google` | `wonder` and its headers |

The platform's `kleaf-scripts/techpack_modules.bzl` lists the targets that go
into `canoe_perf_dist`. Every Bazel label and Kbuild path uses the final
locations `vendor/sony/sm8850{,-modules,-devicetrees}`.

qcacld-3.0 needs `--define=CONFIG_WONDER_SUPPORT=y` to build the wondertap
interface that `wonder.ko` uses, as in the stock kernel. The device tree sets
it with `TARGET_KERNEL_BAZEL_FLAGS`. Without it, qcacld still builds
`CONFIG_DRIVER_PASSTHRU_MODE` and modpost fails on the missing wondertap
symbols.

## Changes

exstrim401's workspace used Qualcomm's modified Kleaf. To build with the AOSP
`build/kernel` that LineageOS uses:

- `treewide: Use soc repo unconditionally`: the `select()`s on Qualcomm's
  `socrepo`/`qtisocrepo` flags resolve to the platform repo.
- `treewide: Replace copy_to_dist_dir with pkg_install`:
  `build/bazel_common_rules` is no longer part of the workspace.
- `qcom: securemsm: Expose SMMU proxy UAPI headers`: used by the platform's
  `canoe_perf_uapi_headers_dist`, as in LineageOS.
- `qcom: Expose modules to the soc kernel`: lets the platform package the
  rmnet-ext and kgsl modules, as in LineageOS.

To build what Sony builds:

- `semc: battchg_ext: Report charger errors to FELS`: links against the
  platform's FELS module and defines `FELS_IF_SUPPORTED`, as Sony's build
  does. The stock `battchg_ext.ko` depends on `fels.ko`.
- `qcom: camera: Select project config from target`: the camera techpack
  picked its Kconfig from Qualcomm's `project_name` flag, which AOSP Kleaf
  does not have, so it built without the Canoe options. It now uses the
  target name, as LineageOS does.

Fixes:

- `qcom: display: Ignore stale expected present times`: without Qsync or AVR,
  the display driver held each commit until the frame's expected present
  time, and so did the CESTA vote before it. Frames that SurfaceFlinger
  composes around a refresh rate switch can carry times from the old rate's
  vsync timeline, up to 60 ms away coming from 15 Hz, which stalled scrolling
  for that long. Times more than two frames away at the current refresh rate
  are now ignored, and such a frame goes out with the next vsync.
- `qcom: audio: Do not wait long for SoundWire broadcasts`: opening or closing a
  port of a SoundWire bus waits for an interrupt, up to 200 ms. The Bluetooth
  bus was seen without any interrupts for a whole session, for a reason that is
  not known. Audio worked, but each change of the codec's settings left the
  headphones silent for 0.8 s longer. The wait is now 20 ms. After that, the
  interrupt handler looks at the status itself, and the kernel log shows it
  (`swrm_wait_for_broadcast: no interrupt`).

The trusty example under `google/common-modules/trusty/build` still targets an
older Kleaf. It is not part of the build.
