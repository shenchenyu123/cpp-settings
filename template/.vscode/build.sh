#!/bin/bash
# 编译当前工程：.c 用 clang，.cpp 用 clang++，链接时自动选对，产物 build/main
# 由 .vscode/tasks.json 调用；也可在终端直接运行

set -e

# 脚本放在 .vscode 里，上一级就是工程根目录
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build

C_FILES=()
CXX_FILES=()

while IFS= read -r -d '' f; do
    rel="${f#./}"
    case "$rel" in
        build/*|.vscode/*|.git/*) continue ;;
    esac
    case "$rel" in
        *.c)              C_FILES+=("$rel") ;;
        *.cpp|*.cc|*.cxx) CXX_FILES+=("$rel") ;;
    esac
done < <(find . -type f \( -name '*.c' -o -name '*.cpp' -o -name '*.cc' -o -name '*.cxx' \) -print0)

if [ ${#C_FILES[@]} -eq 0 ] && [ ${#CXX_FILES[@]} -eq 0 ]; then
    echo "错误：工程里没有找到 .c 或 .cpp 源文件。"
    exit 1
fi

INCLUDES=()
for d in . src include inc headers; do
    [ -d "$d" ] && INCLUDES+=("-I" "$d")
done

OBJ_DIR="build/obj"
rm -rf "$OBJ_DIR"
mkdir -p "$OBJ_DIR"

OBJECTS=()

compile_c() {
    local file="$1"
    local obj="$OBJ_DIR/$(echo "$file" | tr '/' '_').o"
    echo "  clang   $file"
    /usr/bin/clang -std=c17 -g -O0 -Wall -Wextra -fcolor-diagnostics \
        "${INCLUDES[@]}" -c "$file" -o "$obj"
    OBJECTS+=("$obj")
}

compile_cxx() {
    local file="$1"
    local obj="$OBJ_DIR/$(echo "$file" | tr '/' '_').o"
    echo "  clang++ $file"
    /usr/bin/clang++ -std=c++17 -stdlib=libc++ -g -O0 -Wall -Wextra -fcolor-diagnostics \
        "${INCLUDES[@]}" -c "$file" -o "$obj"
    OBJECTS+=("$obj")
}

for f in "${C_FILES[@]}"; do
    compile_c "$f"
done
for f in "${CXX_FILES[@]}"; do
    compile_cxx "$f"
done

# 有 C++ 源文件就用 clang++ 链接（自动带 libc++），纯 C 工程用 clang
if [ ${#CXX_FILES[@]} -gt 0 ]; then
    /usr/bin/clang++ -g "${OBJECTS[@]}" -o build/main
else
    /usr/bin/clang -g "${OBJECTS[@]}" -o build/main
fi

echo "编译完成：build/main（C 源文件 ${#C_FILES[@]} 个，C++ 源文件 ${#CXX_FILES[@]} 个）"
