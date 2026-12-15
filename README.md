# 首取り将棋 同梱エンジン対応ソース (kubitori-shogi-engine)

これは、Android / iOS アプリ「首取り将棋」(Kubitori Shogi) に同梱している
将棋エンジン「やねうら王」の、GPLv3 における対応ソース (corresponding source)
を公開するためのリポジトリです。

This repository publishes the corresponding source, under GPLv3, of the
YaneuraOu shogi engine bundled with the Kubitori Shogi app.

## 同梱形態

- エンジンはアプリ本体とは別プロセスで動作し、USI プロトコル
  (標準入出力) でアプリと通信します。
- Android 版では arm64 向けにビルドした実行ファイルを
  `libyaneuraou.so` (TARGET_CPU=ARMV8 汎用) と
  `libyaneuraou_dotprod.so` (TARGET_CPU=ARMV8_DOTPROD) として同梱しています。
- エディションは `SFNN_ka2_4096_8_64_progress8` です。

## 元リポジトリとコミット

- 元リポジトリ: https://github.com/yaneurao/YaneuraOu
- ベースコミット: `ca1284bfb318e982cb8e13b53f72c40cf0920341` (master)
- 本リポジトリは上記のフォークで、ブランチ `kubitori-shogi-1.3.0` が
  首取り将棋 1.3.0 同梱バイナリの対応ソースです。
  元プロジェクトの README・ドキュメントは元リポジトリを参照してください。

## 変更点

元ソースへの変更は 1 点のみです。

- `source/Makefile` の `LDFLAGS += -lpthread` をコメントアウト
  (Android の bionic libc には libpthread が無いため)

このほか、ソース変更ではなくビルド時のリンクフラグとして
`EXTRA_LDFLAGS="-static-libstdc++ -Wl,-z,max-page-size=16384"` を付けています
(libc++_shared.so 依存の除去と、16KB ページ端末 / Google Play の
16KB 要件への対応)。

## ビルド手順

同梱スクリプトで、アプリ同梱バイナリと同じ条件でビルドできます。

```sh
tool/build-engine.sh <Android NDK のルート> [出力ディレクトリ]
# 例:
tool/build-engine.sh ~/android-ndk-r27c ./dist/arm64-v8a
```

- 検証済み環境: Android NDK r27c / API 24 (aarch64-linux-android24-clang++)
- `YANEURAOU_EDITION=YANEURAOU_ENGINE_SFNN_ka2_4096_8_64_progress8`
- TARGET_CPU=ARMV8 と ARMV8_DOTPROD の 2 種をビルドし、
  LOAD セグメントが 16KB 境界に整列していることを確認します。
- 上記 Makefile の変更はこのブランチに適用済みです。

## 評価関数: つようら王11mini (MIT)

エンジンが使う評価関数 (nn.bin / progress.bin / eval_options.txt) は
「つようら王11mini」で、ライセンスは MIT License です。
本リポジトリには含まれていないため、入手元から別途取得してください。

- 入手元: https://storage.yaneu.com/yaneuraou/TuyouraOu11mini-SFNN_ka2_4096_8_64_progress8-epoch0010-20261003.7z
  (やねうら王 FANBOX 2026-10-14 全体公開記事で配布)
- ライセンス文: [third_party/tuyouraou11mini/LICENSE](third_party/tuyouraou11mini/LICENSE)
  (配布物にライセンス文が含まれていないため、配布元記事の MIT 表記にもとづき
  MIT ライセンス文と著作権表示を添えています)
- アプリでは `assets/engine/` に同梱しています。

## ライセンス

やねうら王は GNU General Public License v3 (GPLv3) で配布されています。
ライセンス文は [LICENSE](LICENSE) を参照してください。
