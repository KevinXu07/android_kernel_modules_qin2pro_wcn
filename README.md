# Wi-Fi, Bluetooth and FM modules for the Qin 2 Pro

Kernel modules for the DuoQin Qin 2 Pro (Unisoc SC9863A with the Marlin2 radio
chip) and its 4.14 kernel, `android_kernel_qin_qin2pro` branch `lineage-24.0`.

| Module | Source |
| --- | --- |
| `sprdwl_ng.ko` | `wlan/marlin3_pcie` |
| `sprdbt_tty.ko` | `bluetooth/driver/tty-sipc` |
| `sprd_fm.ko` | `fm/driver/fm_sipc` |

Based on https://github.com/MotorolaMobilityLLC/kernel-modules-wcn, branch
`R-11-release-RON`. The Bluetooth driver is from `R-11-release-RONS`. The commits
after `f732225` are the changes for this phone: the driver was written for
Marlin3 and had to learn the messages of the Marlin2 firmware. They are described
in `patches/wcn_mod/README.md` of the device tree.

## Build

```sh
LOS=<LineageOS 24 tree> qin2pro/build.sh \
    $LOS/kernel/sprd/qin2pro \
    $LOS/out/target/product/qin2pro/obj/KERNEL_OBJ <work dir>
```

Build the kernel first (`m kernel`), and repeat this after every kernel change
that alters symbol versions: the kernel rejects modules that do not match. Check
with `tools/check_module_crc.py` of the device tree, `android_device_qin_qin2pro`.
The modules in `android_vendor_qin_qin2pro` were built this way. They do not load
on the kernel of the `lineage-19.1` branches, which is built with GCC 4.9.

Then compare with a module that works. Symbol versions do not show a missing
device name or parameter:

```sh
qin2pro/compare_modules.py <old sprdwl_ng.ko> <new sprdwl_ng.ko>
```

The Wi-Fi module needs the name `sprd,sp9863a` in its device table. Without it the
module loads, but `wlan0` never appears.

## License

GPL version 2, as declared in the modules.
