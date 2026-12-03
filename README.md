# Sony pdx267 — kernel modules

Внешние модули для GKI 6.12.69 и Sony XQ-GE54 / SM8850.
Путь в kernel workspace: **`vendor/sony/sm8850-modules`**.

## Исходники

- `qcom/` — Qualcomm techpacks, WLAN platform и qcacld.
- `nxp/` — NFC.
- `semc/` — Sony drivers.
- `google/` — Wonder и common modules.

Sony platform/techpacks происходят из архива `73.1.A.2.74`.
WLAN/Wonder используют согласованный публичный/adapted source cohort.
Эти исходники используются в порте `.100`, но не выдаются за отдельно
опубликованный Sony `.100` release.

## Прямая сборка

Bazel labels и Kbuild references указывают на окончательные пути
`vendor/sony/sm8850{,-modules,-devicetrees}`. В девяти trace headers
исправлены пути повторного включения заголовков. Staging-копирование
через прежний `prepare-workspace.py` больше не требуется.

Сборку запускает device `kernel-native.mk` через platform target
`//vendor/sony/sm8850/lineage:lineage_dist`. Нужны соседние platform,
devicetrees, закреплённый AOSP common и Sony/DDK Kleaf с toolchains.
Camera собирается с `project_name=canoe`, Wonder включён.
FELS и MMC error logger исключены; hardware actions display/charging сохранены.

Для подготовленного Android checkout:

```sh
source build/envsetup.sh
lunch lineage_pdx267 cp2a userdebug
m -j16 kernel
```

Jobs не фиксируются в device tree; лимиты вложенной сборки при необходимости
задаются через `TARGET_KERNEL_BAZEL_FLAGS`.

## Проверка

Прямая раскладка собрана. Проверены 519 modules (416 vendor + 103 GKI),
отсутствие missing imports/CRC conflicts и подписи всех GKI modules.
Imports/exports/KCFI/vermagic совпали с qualified native v8.
В kernel config изменено только `CONFIG_SYSTEM_TRUSTED_KEYS`: stock
certificate удалён. Все 103 GKI signatures проверены с сертификатом
новой сборки; MODULE_SIG_PROTECT, MODVERSIONS и CFI сохранены.
Готовность partition images, загрузка на телефоне и OTA этим не подтверждены.

Прежний export, его manifests и staging-script сохранены в
`artifacts/native-kernel-repositories-20261116/previous-modules-export`.
Их hashes описывают прежнюю раскладку, а не эту папку.
Новых commits/push нет.
