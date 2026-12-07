#!/bin/bash
# install.sh —— 安装全局 C/C++ 构建与调试配置
#
# 做三件事：
#   1. 复制 cc-build.sh 到 ~/.local/bin
#   2. 在 VS Code 用户目录写入 tasks.json（路径按当前用户动态生成）
#   3. 在 VS Code 用户目录写入 launch.json
#
# 重复运行会覆盖 tasks.json 与 launch.json。若你改过这两个文件，
# 先备份或改用「方式二」只复制工程模板。

set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$HOME/.local/bin"
VSCODE_USER="$HOME/Library/Application Support/Code/User"

echo "仓库目录：$REPO_DIR"

# 1. 安装构建脚本
mkdir -p "$BIN_DIR"
cp "$REPO_DIR/cc-build.sh" "$BIN_DIR/cc-build.sh"
chmod 755 "$BIN_DIR/cc-build.sh"
echo "已安装：$BIN_DIR/cc-build.sh"

# 2. 检查 VS Code 用户目录
if [ ! -d "$VSCODE_USER" ]; then
    echo "错误：找不到 VS Code 用户目录："
    echo "  $VSCODE_USER"
    echo "请先启动一次 VS Code，再重新运行本脚本。"
    exit 1
fi

BUILD_SCRIPT="$BIN_DIR/cc-build.sh"

# 3. 写 tasks.json（用当前用户的实际路径，不写死）
TASKS_TMP="$VSCODE_USER/tasks.json.cc-build"
cat > "$TASKS_TMP" <<EOF
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "cc: build active file",
            "type": "shell",
            "command": "$BUILD_SCRIPT",
            "args": [
                "\${file}",
                "\${workspaceFolder}"
            ],
            "options": {
                "cwd": "\${fileDirname}"
            },
            "group": {
                "kind": "build",
                "isDefault": true
            },
            "problemMatcher": {
                "base": "\$gcc",
                "fileLocation": [
                    "autoDetect",
                    "\${workspaceFolder}"
                ]
            },
            "detail": "按后缀选编译器：.c 用 clang，.cpp 用 clang++；工程内有 .vscode/build.sh 时优先用它"
        }
    ]
}
EOF
mv "$TASKS_TMP" "$VSCODE_USER/tasks.json"
echo "已写入：$VSCODE_USER/tasks.json"

# 4. 写 launch.json
LAUNCH_TMP="$VSCODE_USER/launch.json.cc-build"
cat > "$LAUNCH_TMP" <<'EOF'
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "C/C++: 编译并调试当前文件",
            "type": "cppdbg",
            "request": "launch",
            "program": "${workspaceFolder}/build/main",
            "args": [],
            "stopAtEntry": false,
            "cwd": "${workspaceFolder}",
            "environment": [],
            "externalConsole": false,
            "MIMode": "lldb",
            "preLaunchTask": "cc: build active file",
            "setupCommands": [
                {
                    "description": "让 STL 容器在调试面板里可读",
                    "text": "settings set target.pretty-print-callback true",
                    "ignoreFailures": true
                }
            ]
        },
        {
            "name": "C/C++: 单文件模式（未打开文件夹时用这个）",
            "type": "cppdbg",
            "request": "launch",
            "program": "${fileDirname}/build/main",
            "args": [],
            "stopAtEntry": false,
            "cwd": "${fileDirname}",
            "environment": [],
            "externalConsole": false,
            "MIMode": "lldb",
            "preLaunchTask": "cc: build active file",
            "setupCommands": [
                {
                    "description": "让 STL 容器在调试面板里可读",
                    "text": "settings set target.pretty-print-callback true",
                    "ignoreFailures": true
                }
            ]
        }
    ]
}
EOF
mv "$LAUNCH_TMP" "$VSCODE_USER/launch.json"
echo "已写入：$VSCODE_USER/launch.json"

# 5. 工具链自检
echo
echo "工具链检查："
if command -v clang >/dev/null 2>&1; then
    echo "  clang: $(clang --version | head -1)"
else
    echo "  clang: 未找到，请运行 xcode-select --install"
fi

echo
echo "安装完成。新建文件夹写 .c 或 .cpp，按 F5 即可编译运行。"
echo "多文件工程用：$REPO_DIR/new-project.sh 目标目录 c"
