# 添加依赖流程

## 1. 确认需求
在添加依赖前，请确认该依赖是项目必需的，且版本符合团队安全规范。

## 2. 操作步骤

在仓库根目录下执行：

```bash
./scripts/add_dep.sh <module-path> <version>
```

例如：
```bash
./scripts/add_dep.sh gorm.io/gorm v1.25.5
```

脚本会自动执行以下操作：
1. 设置 `GOMODCACHE` 环境变量指向本地 `pkg/mod`。
2. 执行 `go get` 更新 `go.mod` 和 `go.sum`。
3. 执行 `go mod tidy` 清理。
4. 触发下载，将源码包和元数据缓存到 `pkg/mod`。

## 3. 提交审核
操作完成后，请提交以下变更：
- `go.mod`
- `go.sum`
- `pkg/mod/` 下由于新增依赖产生的文件
- `CHANGELOG.md` (请手动更新)

## 4. 常见问题
- **下载失败**：请检查网络连接或代理设置。脚本默认使用环境中的 `GOPROXY`（通常为 `https://proxy.golang.org`）。
