#!/usr/bin/env bash
# 首取り将棋に同梱するやねうら王 (SFNN_ka2_4096_8_64_progress8 /
# つようら王11mini用) を Android arm64 向けにクロスビルドする。
#
# 使い方:
#   tool/build-engine.sh <NDKのルート> [出力ディレクトリ]
# 例:
#   tool/build-engine.sh ~/android-ndk-r27c ./dist/arm64-v8a
#
# 出力:
#   <出力ディレクトリ>/libyaneuraou.so          (TARGET_CPU=ARMV8 汎用)
#   <出力ディレクトリ>/libyaneuraou_dotprod.so  (TARGET_CPU=ARMV8_DOTPROD)
#
# 本体Makefileへの変更は1点のみ (このブランチに適用済み):
#   - `LDFLAGS += -lpthread` を除去 (Android bionic に libpthread が無い)
# さらに EXTRA_LDFLAGS で
#   -static-libstdc++                 libc++_shared.so 依存を消す
#   -Wl,-z,max-page-size=16384        16KBページ端末 (Android 15+) と
#                                     Google Play の 16KB 要件に合わせる
# 並列数は JOBS (既定2。LTO はメモリを食うので控えめに)。
# 検証済み: やねうら王 master ca1284bf / NDK r27c / API 24。
set -euo pipefail

NDK=${1:?NDK root}
SRC=$(cd "$(dirname "$0")/.." && pwd)
OUT=${2:-"$SRC/dist/arm64-v8a"}
WORK=${WORK:-"$SRC/engine-build"}
EDITION=YANEURAOU_ENGINE_SFNN_ka2_4096_8_64_progress8
CXX="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang++"
READELF="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf"
[ -x "$CXX" ] || { echo "clang++ not found: $CXX" >&2; exit 1; }

# Makefile は python コマンドを呼ぶので python3 へのシムを用意する。
SHIM="$WORK/bin"
mkdir -p "$SHIM" "$OUT"
command -v python >/dev/null || ln -sf "$(command -v python3)" "$SHIM/python"
export PATH="$SHIM:$PATH"

build() {
  local cpu=$1 name=$2 dir="$WORK/$1"
  rm -rf "$dir"
  mkdir -p "$dir"
  # .git と作業・出力ディレクトリを除いてソース一式を複製する
  (cd "$SRC" && tar --exclude='./.git' --exclude='./engine-build' \
      --exclude='./dist' -cf - .) | (cd "$dir" && tar -xf -)
  # 適用済みブランチでは一致しない (念のためのガード)
  sed -i 's/^LDFLAGS += -lpthread/#LDFLAGS += -lpthread (Android bionic)/' "$dir/source/Makefile"
  make -C "$dir/source" clean >/dev/null 2>&1 || true
  make -C "$dir/source" -j"${JOBS:-2}" normal \
    TARGET_CPU="$cpu" COMPILER="$CXX" YANEURAOU_EDITION="$EDITION" \
    EXTRA_LDFLAGS="-static-libstdc++ -Wl,-z,max-page-size=16384" > "$WORK/build-$cpu.log" 2>&1
  cp "$dir/source/YaneuraOu-by-gcc" "$OUT/$name"
  # 16KB 境界で LOAD されること (4KB のままだと16KBページ端末で起動できない)
  if "$READELF" -lW "$OUT/$name" | awk '$1=="LOAD" && $NF!="0x4000"{bad=1} END{exit !bad}'; then
    echo "LOAD segment is not 16KB aligned: $OUT/$name" >&2; exit 1
  fi
  echo "$cpu -> $OUT/$name"
  sha256sum "$OUT/$name"
}

build ARMV8 libyaneuraou.so
build ARMV8_DOTPROD libyaneuraou_dotprod.so
