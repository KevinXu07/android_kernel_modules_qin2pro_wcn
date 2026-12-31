#!/bin/bash
# Build the Wi-Fi, Bluetooth and FM modules of the Qin 2 Pro against a finished kernel.
#
#   LOS=<LineageOS 24 tree> qin2pro/build.sh <kernel source> <kernel output> <work dir>
#
# <kernel output> must already contain Module.symvers from the kernel that will
# be flashed, in a LineageOS build out/target/product/qin2pro/obj/KERNEL_OBJ. A
# later kernel change can alter symbol CRCs; then build again. The result is in
# <work dir>/ko, the sources are not touched.
set -e
[ $# = 3 ] && [ -d "$LOS/prebuilts" ] || { sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 1; }
H=$(cd "$(dirname "$0")/.." && pwd); KS=$(realpath "$1"); KO=$(realpath "$2"); mkdir -p "$3/ko"; W=$(realpath "$3")
L=$(realpath "$LOS"); J=${J:-$(nproc)}
[ -f "$KO/Module.symvers" ] || { echo "no Module.symvers in $KO"; exit 1; }
export PATH=$L/prebuilts/tools-lineage/linux-x86/bin:$L/prebuilts/build-tools/linux-x86/bin:$L/prebuilts/clang/host/linux-x86/${CLANG:-clang-r596125}/bin:$PATH
export PERL5LIB=$L/prebuilts/tools-lineage/common/perl-base
SR=$L/prebuilts/gcc/linux-x86/host/x86_64-linux-glibc2.17-4.8/sysroot; KT=$L/prebuilts/kernel-build-tools/linux-x86
K=(LLVM=1 LLVM_IAS=1 ARCH=arm64 "HOSTCFLAGS=--sysroot=$SR -I$KT/include" "HOSTLDFLAGS=--sysroot=$SR -Wl,-rpath,$KT/lib64 -L $KT/lib64 -fuse-ld=lld --rtlib=compiler-rt")
# kbuild writes next to the sources, so build a copy
rm -rf "$W/src"; mkdir "$W/src"; cp -r "$H"/{wlan,bluetooth,fm} "$W/src/"
export BSP_BOARD_WLAN_DEVICE=marlin3_sipc BSP_BOARD_UNISOC_WCN_SOCKET=sipc BSP_MODULES_OUT=$W/src
for d in wlan bluetooth/driver fm/driver; do
	make -j$J -C "$KS" O="$KO" "${K[@]}" CROSS_COMPILE=aarch64-linux-gnu- CC=clang LD=ld.lld KCFLAGS=-Wno-error M="$W/src/$d" modules
	cp "$W/src/$d/"*.ko "$W/ko/"
done
