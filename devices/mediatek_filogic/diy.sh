#!/bin/bash

shopt -s extglob
SHELL_FOLDER=$(dirname $(readlink -f "$0"))

#bash $SHELL_FOLDER/../common/kernel_6.6.sh

sed -i -E -e 's/ ?root=\/dev\/fit0 rootwait//' -e "/rootdisk =/d" -e '/bootargs.* = ""/d' target/linux/mediatek/dts/*{qihoo-360t7,netcore-n60*,h3c-magic-nx30-pro,jdcloud-re-cp-03,cmcc-rax3000m,jcg-q30-pro,tplink-tl-xdr*,abt-asr3000,komi-a31,nokia-ea0326gmp,bt-r320}*.dts*

# ---- Super Gateway S20P (MT7986A) ----
# 官方 openwrt 没有这台机器：把 Device 定义插到 filogic.mk 的 DEVICE_VARS 之后。
# 不能追加到文件末尾——01-360t7.patch 等补丁的最后一个 hunk 以文件尾作为上下文。
python3 - <<'S20P_PY'
import sys

path = "target/linux/mediatek/image/filogic.mk"
block = """
define Device/supergateway_s20p
  DEVICE_VENDOR := Super Gateway
  DEVICE_MODEL := S20P
  DEVICE_DTS_DIR := ../dts
  DEVICE_DTS := mt7986a-supergateway-s20p
  DEVICE_PACKAGES := kmod-mt7915e kmod-mt7916-firmware kmod-mt7986-firmware mt7986-wo-firmware \\
    kmod-usb3 e2fsprogs f2fsck mkf2fs
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += supergateway_s20p
"""

src = open(path).read()
if "Device/supergateway_s20p" in src:
    sys.exit(0)

anchor = "DEVICE_VARS += SUPPORTED_TELTONIKA_HW_MODS\n"
if anchor in src:
    src = src.replace(anchor, anchor + block, 1)
else:
    src = src.rstrip("\n") + "\n" + block

open(path, "w").write(src)
S20P_PY
