# Go Module Mirror Codebase

此仓库作为内部 **Go 依赖声明源** 与 **离线镜像仓库**，为内网环境提供构建所需的 Go Modules。

## ⚠️ 核心原则

1.  **唯一受信源**：内网项目构建时仅信任此仓库提供的 `go.sum` 和 `pkg/mod` 缓存。
2.  **不可变性**：`pkg/mod` 中的内容在发布版本后严禁修改，只能通过追加新版本号进行增量更新。
3.  **非业务仓库**：严禁在此仓库中存放任何业务代码。

## 📁 目录结构

```
go-module-mirror/
├── go.mod               # 依赖声明入口 (Source of Truth)
├── go.sum               # 校验和文件
├── pkg/mod/             # 离线模块缓存 (ZIP only)
├── scripts/             # 维护工具脚本 (Bash & PowerShell)
│   ├── add_dep.sh / .ps1           # 添加新依赖
│   ├── build_mirror.sh / .ps1      # 重建/刷新本地缓存
│   ├── verify.sh / .ps1            # 完整性校验
│   └── import_from_gomod.sh / .ps1 # 批量导入
├── docs/                # 操作流程文档
│   ├── offline-usage.md # 离线部署与使用指南
│   ├── maintenance.md   # 日常维护与增量同步 (NEW!)
│   └── ...
├── VERSION              # 当前镜像版本
└── CHANGELOG.md         # 变更记录
```

## 🚀 快速开始

### 环境要求
- **macOS / Linux**: 使用 `.sh` 脚本 (需安装 Bash, 通常默认自带)。
- **Windows**: 使用 `.ps1` 脚本 (需 PowerShell 5.1+)。

### 1. 添加/更新依赖

不要直接编辑 `go.mod`，请使用脚本以确保缓存同步更新。

**macOS / Linux:**
```bash
# 格式: ./scripts/add_dep.sh <package> [version]
./scripts/add_dep.sh github.com/gin-gonic/gin v1.9.1
```

**Windows (PowerShell):**
```powershell
.\scripts\add_dep.ps1 github.com/gin-gonic/gin v1.9.1
```

### 2. 批量导入现有项目
你可以快速将一个已有项目的 `go.mod` 依赖全部导入到本仓库：

**macOS / Linux:**
```bash
./scripts/import_from_gomod.sh /path/to/existing/project/go.mod
```

**Windows (PowerShell):**
```powershell
.\scripts\import_from_gomod.ps1 C:\path\to\existing\project\go.mod
```

### 3. 验证仓库完整性

在提交代码前，务必运行校验：

```bash
# macOS / Linux
./scripts/verify.sh

# Windows
.\scripts\verify.ps1
```

## 📦 如何在内网项目中使用

**详细部署指南请参阅 [docs/offline-usage.md](docs/offline-usage.md)**

简要配置：
```bash
export GOPROXY=off
export GOMODCACHE=/path/to/go-module-mirror/pkg/mod
export GOSUMDB=off
```
