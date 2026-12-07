# macOS C/C++ 开发环境配置

[![Release](https://img.shields.io/github/v/release/shenchenyu123/cpp-settings)](https://github.com/shenchenyu123/cpp-settings/releases)
[![License](https://img.shields.io/github/license/shenchenyu123/cpp-settings)](LICENSE)

在 VS Code 里写 C 和 C++，按 `F5` 就能编译运行。适用于 macOS 搭配 Apple clang。

当前版本 **v1.0.0**，更新记录见 [CHANGELOG.md](CHANGELOG.md)。

## 解决什么问题

用 VS Code 写 C/C++ 最常见的两个坑：

**一是 `.c` 文件被当成 C++ 编译。** 很多人把 `compilerPath` 设成 `clang++`，然后下面这行标准 C 代码就编译不过了：

```c
int *p = malloc(3 * sizeof(int));
```

```
error: cannot initialize a variable of type 'int *' with an rvalue of type 'void *'
```

**二是编译任务只认一种后缀。** 只写 `*.cpp` 的话，纯 C 工程一个文件都收不进来，而且命令返回 0，看着像成功，实际没有产物。

本项目按文件后缀区分编译器，两个问题都解决。

## 快速开始

### 方式一：安装全局配置（推荐）

装一次，之后任何文件夹新建 `.c` 或 `.cpp` 都能按 `F5` 运行。

```bash
git clone <你的仓库地址> ~/cpp-settings
cd ~/cpp-settings
./install.sh
```

`install.sh` 会做三件事：

- 把 `cc-build.sh` 复制到 `~/.local/bin`
- 在 VS Code 用户目录写入 `tasks.json` 与 `launch.json`

### 方式二：只复制工程模板

不想改全局配置的话，把 `template/.vscode` 复制到你的工程根目录：

```bash
cp -R ~/cpp-settings/template/.vscode 你的工程目录/
chmod +x 你的工程目录/.vscode/build.sh
```

## 编译器怎么选

| 文件后缀 | 编译器 | 标准 |
| --- | --- | --- |
| `.c` | `clang` | C17 |
| `.cpp` / `.cc` / `.cxx` | `clang++` | C++17 |

链接阶段自动决定：有 C++ 源文件就用 `clang++` 链接（自动带 libc++），纯 C 工程用 `clang`。

## 单文件与多文件

全局脚本会先看工程里有没有 `.vscode/build.sh`：

- **有**：交给它编译全部源文件，支持多文件工程
- **没有**：只编译当前活动文件，适合随手写一个单文件

两种情况产物都落在 `build/main`，所以调试路径不用改。

### 新建多文件工程

```bash
./new-project.sh ~/my-c c        # 生成 main.c
./new-project.sh ~/my-cpp cpp    # 生成 main.cpp
```

第二个参数写 `c` 生成 C 示例，写 `cpp` 生成 C++ 示例，不写默认 C++。目标目录已有 `.vscode` 时脚本中止，不覆盖。

## 快捷键

| 操作 | 快捷键 |
| --- | --- |
| 编译并调试 | `F5` |
| 只运行不调试 | `⌃F5` |
| 打断点 | 点行号左侧，或 `F9` |
| 清理产物 | `⇧⌘P` → 运行任务 → clean |

## 目录结构

```
.
├── install.sh                 一键安装全局配置
├── cc-build.sh                全局构建脚本（按后缀选编译器）
├── new-project.sh             新建多文件工程
├── vscode-config/             用户级配置参考（install.sh 会生成等价文件）
│   ├── tasks.json
│   └── launch.json
└── template/                  工程级模板
    ├── .vscode
    │   ├── build.sh           递归编译全部源文件
    │   ├── tasks.json
    │   ├── launch.json
    │   └── c_cpp_properties.json
    └── src
        ├── main.c              C 示例
        └── main.cpp            C++ 示例
```

`vscode-config/` 里的 `tasks.json` 中 `command` 是占位符 `REPLACE_WITH_ABS_PATH`。
不要直接复制，用 `install.sh` 安装，它会按你的实际用户目录生成正确路径。

## 前置条件

- macOS（Apple Silicon 或 Intel）
- Xcode Command Line Tools：`xcode-select --install`
- VS Code，装了 C/C++ 扩展（`ms-vscode.cpptools`）

检查工具链：

```bash
clang --version
xcode-select -p
```

## 说明

- 调试器用的是 C/C++ 扩展自带的 `lldb-mi`，不需要单独装 LLDB
- 头文件搜索路径自动包含工程根目录、`src/`、`include/`、`inc/`、`headers/`
- 编译带 `-g -O0`，保证变量不被优化掉，调试面板能看到值

## 常见问题

**两个 `main` 链接冲突**：编译任务把所有源文件一起链接。多练习请拆成多个工程目录。

**改了标准**：改 `build.sh` 里的 `-std=c17` / `-std=c++17`，并把 `c_cpp_properties.json` 的 `cStandard` / `cppStandard` 同步，否则编辑器提示与实际编译不一致。

**用 Homebrew 版 GCC**：把 `build.sh` 里的路径换成 `/opt/homebrew/bin/gcc-14` / `g++-14`，`launch.json` 的 `MIMode` 改成 `gdb` 并补 `miDebuggerPath`。

**`permission denied`**：`.vscode/build.sh` 丢了可执行权限，`chmod +x` 一下。

## 已实测的场景

- 纯 C（2 个 `.c`）、纯 C++（2 个 `.cpp`）、混合（`.cpp` + `.c`）、多级子目录加 `include/`
- 裸文件夹单文件，`.c` 与 `.cpp` 分别按 C17 / C++17 编译
- C 断点命中，`Locals` 读到指针与整数
- C++ 断点命中，`std::vector` 显示为 `size=3`
- 空工程明确报错并返回非零退出码

## License

MIT
