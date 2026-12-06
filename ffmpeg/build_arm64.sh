#!/bin/bash
# media3 1.11.1 decoder_ffmpeg 용 FFmpeg 6.0 — arm64-v8a 전용, LGPL(--enable-gpl/--enable-nonfree 없음).
# MSYS2 bash 에서 실행. 결과: $OUT/arm64-v8a/lib*.a + configure 줄 기록.
set -eu
NDK=/c/Android/sdk/ndk/26.3.11579264
TC=$NDK/toolchains/llvm/prebuilt/windows-x86_64/bin
API=30
SRC=/c/xreal_aura/ffbuild/ffmpeg
OUT=/c/xreal_aura/ffbuild/android-libs
DECODERS="aac ac3 eac3 dca truehd mlp flac alac vorbis opus mp3 mp3float"
OPTS="--target-os=android --enable-cross-compile --arch=aarch64 --cpu=armv8-a
 --cc=$TC/clang.exe --cxx=$TC/clang++.exe --ld=$TC/clang.exe
 --nm=$TC/llvm-nm.exe --ar=$TC/llvm-ar.exe --ranlib=$TC/llvm-ranlib.exe --strip=$TC/llvm-strip.exe
 --extra-cflags=--target=aarch64-linux-android$API --extra-ldflags=--target=aarch64-linux-android$API
 --enable-static --disable-shared --disable-doc --disable-programs --disable-everything
 --disable-avdevice --disable-avformat --disable-swscale --disable-postproc --disable-avfilter
 --disable-symver --enable-swresample --disable-v4l2-m2m --disable-vulkan --disable-debug
 --libdir=$OUT/arm64-v8a --prefix=$OUT/prefix"
for d in $DECODERS; do OPTS="$OPTS --enable-decoder=$d"; done
cd "$SRC"
echo "./configure $OPTS" > $OUT.configure.txt
./configure $OPTS
grep -E "^License|^#define CONFIG_GPL|^#define CONFIG_NONFREE" ffbuild/config.log config.h 2>/dev/null | head || true
grep -E "CONFIG_GPL |CONFIG_NONFREE |CONFIG_VERSION3 " config.h
make -j"$(nproc)"
make install-libs
ls -la $OUT/arm64-v8a
