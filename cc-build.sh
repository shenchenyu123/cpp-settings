#!/bin/bash
# cc-build.sh —— 全局 C/C++ 构建脚本
#
# 用法：
#   cc-build.sh <当前文件> [工程根目录]
#
# 行为：
#   1. 工程里有 .vscode/build.sh → 交给它编译整个工程（多文件）
#   2. 否则只编译传入的那个文件（裸文件夹写单个文件）
#
# 两种情况下产物都固定为 <工程根目录>/build/main，方便 launch.json 统一引用。
#
# .c 用 clang 按 C17 编译，.cpp/.cc/.cxx 用 clang++ 按 C++17 编译。
# 这样 C 代码不会被当成 C++，避免 void* 隐式转换之类的报错。

set -e

TARGET_FILE="${1:-}"
WORKSPACE="${2:-$PWD}"

if [ -z "$WORKSPACE" ] || [ ! -d "$WORKSPACE" ]; then
    WORKSPACE="$PWD"
fi

# 优先使用工程自带的构建脚本
if [ -x "$WORKSPACE/.vscode/build.sh" ]; then
    echo "使用工程构建脚本：$WORKSPACE/.vscode/build.sh"
    exec "$WORKSPACE/.vscode/build.sh"
fi

if [ -z "$TARGET_FILE" ]; then
    echo "错误：当前工程没有 .vscode/build.sh，且未指定要编译的文件。"
    echo "提示：在 VS Code 里请先打开一个 .c 或 .cpp 文件，再按 F5。"
    exit 1
fi

if [ ! -f "$TARGET_FILE" ]; then
    echo "错误：找不到文件 $TARGET_FILE"
    exit 1
fi

BASE="$(basename "$TARGET_FILE")"
EXT="${BASE##*.}"

mkdir -p "$WORKSPACE/build"
OUT="$WORKSPACE/build/main"

case "$EXT" in
    c)
        echo "clang   $BASE  (C17)"
        /usr/bin/clang -std=c17 -g -O0 -Wall -Wextra -fcolor-diagnostics \
            "$TARGET_FILE" -o "$OUT"
        ;;
    cpp|cc|cxx)
        echo "clang++ $BASE  (C++17)"
        /usr/bin/clang++ -std=c++17 -stdlib=libc++ -g -O0 -Wall -Wextra -fcolor-diagnostics \
            "$TARGET_FILE" -o "$OUT"
        ;;
    *)
        echo "错误：$BASE 不是 C/C++ 源文件。"
        exit 1
        ;;
esac

echo "已生成：$OUT"
