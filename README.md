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
├── go.sum               # 校验和文件 (不可缺失)
├── pkg/mod/             # 离线模块缓存 (GOMODCACHE)
├── scripts/             # 维护工具脚本
│   ├── add_dep.sh       # [常用] 添加新依赖
│   ├── build_mirror.sh  # 重建/刷新本地缓存
│   └── verify.sh        # 完整性校验
├── docs/                # 操作流程文档
├── VERSION              # 当前镜像版本
└── CHANGELOG.md         # 变更记录
```

## 🚀 快速开始

### 1. 添加/更新依赖

不要直接编辑 `go.mod`，请使用脚本以确保缓存同步更新。

```bash
# 格式: ./scripts/add_dep.sh <package> [version]
./scripts/add_dep.sh github.com/gin-gonic/gin v1.9.1
```

### 2. 验证仓库完整性

在提交代码前，务必运行校验：

```bash
./scripts/verify.sh
```

## 📦 如何在内网项目中使用

在内网构建服务器或开发机上，配置 `GOPROXY` 为 `off` 并将 `GOMODCACHE` 指向本仓库的 `pkg/mod` 目录（通常通过挂载或只读拷贝实现），或者配置 `GOPROXY` 指向基于此仓库搭建的文件服务器。

详情请参考 `docs/` 下的指南。
