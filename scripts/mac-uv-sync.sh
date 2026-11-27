#!/usr/bin/env bash
# Run the ink-detection tutorial's setup step on macOS with Homebrew's LLVM toolchain.
# Every setting below is copied from the project's own Mac configuration
# (volume-cartographer/CMakePresets.json, preset "macos-homebrew-llvm", and
# volume-cartographer/scripts/build_macos.sh). Nothing is changed permanently:
# the settings apply only while this script runs.
set -euo pipefail

BREW="$(brew --prefix)"
LLVM="$BREW/opt/llvm/bin"

export PATH="$LLVM:$PATH"
export CC="$LLVM/clang"
export CXX="$LLVM/clang++"
export SDKROOT="$(xcrun --show-sdk-path)"

# Homebrew's sqlite and openssl are not on the default search path.
export CMAKE_PREFIX_PATH="$BREW/opt/sqlite:$BREW/opt/openssl@3${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
export PKG_CONFIG_PATH="$BREW/opt/sqlite/lib/pkgconfig:$BREW/opt/openssl@3/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

# Use LLVM's archive tools. Apple's ar/ranlib cannot index the object files
# Homebrew clang produces with -flto=thin, which leaves the static libraries
# without a symbol table and makes the link fail.
export CMAKE_ARGS="-DCMAKE_AR=$LLVM/llvm-ar -DCMAKE_RANLIB=$LLVM/llvm-ranlib -DCMAKE_C_COMPILER_AR=$LLVM/llvm-ar -DCMAKE_C_COMPILER_RANLIB=$LLVM/llvm-ranlib -DCMAKE_CXX_COMPILER_AR=$LLVM/llvm-ar -DCMAKE_CXX_COMPILER_RANLIB=$LLVM/llvm-ranlib -DCMAKE_NM=$LLVM/llvm-nm"

cd "$HOME/Projects/villa/vesuvius"
uv sync --extra models "$@"
