#!/bin/bash
set -e
git config user.name "ci" && git config user.email "ci@local"
HOST="https://github.com"
REPO="openwrt/openwrt.git"
git fetch "$HOST/$REPO" pull/26552/head:dev
git cherry-pick dev || {
  git checkout --ours target/linux/ipq806x/base-files/etc/board.d/02_network
  git add target/linux/ipq806x/base-files/etc/board.d/02_network
  git cherry-pick --continue --no-edit
}
python3 - << 'PY'
a = open("target/linux/ipq806x/dts/qcom-ipq8064-nbg6816.dts").read()
b = open("target/linux/ipq806x/dts/qcom-ipq8065-nbg6817.dts").read()
a = a.replace("serial0 = &gsbi4_serial;", "serial0 = &gsbi4_serial;\n\t\tmdio-gpio0 = &mdio0;")
a = a[:a.index("\tswitch@10 {")] + b[b.index("\tswitch@10 {"):b.index("\n};\n\n&gmac1 {")] + a[a.index("\n};\n\n/* The MACs"):]
a = a[:a.index("&gmac1 {")] + b[b.index("&gmac1 {"):b.index("\n&sdcc1 {")] + a[a.index("\n&hs_phy_0 {"):]
open("target/linux/ipq806x/dts/qcom-ipq8064-nbg6816.dts", "w").write(a)
PY
grep -rl "zyxel,nbg6817" target/linux/ipq806x/base-files/ | xargs -r sed -i 's/zyxel,nbg6817/zyxel,nbg6816|\\\n\tzyxel,nbg6817/g'
