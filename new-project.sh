#!/bin/bash
# 用法: ./new-project.sh 项目路径 [c|cpp]
# 在指定目录生成 .vscode 配置与一个可运行的示例源文件

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/template"

if [ -z "$1" ]; then
    echo "用法: $0 <项目路径> [c|cpp]"
    exit 1
fi

TARGET="$1"
if [ "${TARGET:0:1}" != "/" ]; then
    TARGET="$PWD/$TARGET"
fi

LANG_KIND="${2:-}"
case "$LANG_KIND" in
    c|C)   SAMPLE="main.c";  ;;
    cpp|C++|cxx) SAMPLE="main.cpp" ;;
    *)
        # 不指定时默认给 C++ 示例，两种都能编
        SAMPLE="main.cpp"
        ;;
esac

if [ -e "$TARGET/.vscode" ]; then
    echo "已存在 $TARGET/.vscode，为避免覆盖已中止。"
    exit 1
fi

mkdir -p "$TARGET/src"
cp -R "$TEMPLATE_DIR/.vscode" "$TARGET/"
chmod +x "$TARGET/.vscode/build.sh"

# 目标目录里已有源文件就不放示例，免得出现两个 main
if ! find "$TARGET" -maxdepth 2 -name '*.c' -o -maxdepth 2 -name '*.cpp' | grep -q .; then
    cp "$TEMPLATE_DIR/src/$SAMPLE" "$TARGET/$SAMPLE"
    echo "已放入示例: $SAMPLE"
fi

echo "已创建: $TARGET"
echo "用 VS Code 打开该文件夹，⇧⌘B 编译，F5 调试。"
