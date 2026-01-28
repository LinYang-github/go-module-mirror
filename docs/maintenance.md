# 镜像仓库维护指南

本文档面向 **外网维护人员**，说明如何日常维护 `go-module-mirror` 仓库并将变更同步到内网。

## 1. 日常维护流程

### 1.1 新增/升级依赖

当收到开发者的依赖申请后，在**外网维护机**上执行：

```bash
cd /path/to/go-module-mirror

# 单个依赖
./scripts/add_dep.sh github.com/new/package v1.2.3

# 或从某个项目的 go.mod 批量导入
./scripts/import_from_gomod.sh /path/to/project/go.mod
```

### 1.2 验证

确保新增依赖已正确下载：

```bash
./scripts/verify.sh
```

### 1.3 提交变更

```bash
git add .
git commit -m "feat(deps): add github.com/new/package v1.2.3"

# 更新 CHANGELOG.md（手动编辑后再提交）
```

---

## 2. 增量同步到内网

### 2.1 打包增量（推荐）

如果您使用 Git Tag 管理版本，可以只打包自上次发布以来的变更：

```bash
# 假设上次发布的 tag 为 v1.0.0，当前准备发布 v1.1.0
git tag v1.1.0

# 导出自 v1.0.0 以来新增/变更的文件
git diff --name-only v1.0.0 v1.1.0 -- pkg/mod/cache/download | \
    tar -czvf incremental-v1.0.0-to-v1.1.0.tar.gz -T -

# 同时导出新的 go.mod 和 go.sum
cp go.mod go.sum ./
tar -czvf metadata-v1.1.0.tar.gz go.mod go.sum VERSION
```

### 2.2 打包全量（简单但体积大）

如果不想计算增量，可以直接打包整个 cache 目录：

```bash
tar -czvf go-module-mirror-full-v1.1.0.tar.gz \
    go.mod go.sum VERSION CHANGELOG.md \
    pkg/mod/cache/download
```

### 2.3 传输

将压缩包通过安全通道（刻盘、安全文件传输等）送达内网。

---

## 3. 内网侧应用更新

在内网 GOPROXY 服务器上执行：

### 3.1 解压增量包

```bash
cd /opt/go-module-mirror

# 解压增量（自动覆盖）
tar -xzvf /path/to/incremental-v1.0.0-to-v1.1.0.tar.gz

# 解压元数据
tar -xzvf /path/to/metadata-v1.1.0.tar.gz
```

### 3.2 解压全量包（如果使用全量方式）

```bash
cd /opt
tar -xzvf /path/to/go-module-mirror-full-v1.1.0.tar.gz
```

### 3.3 验证服务可用

```bash
# 测试 GOPROXY 服务是否能访问新模块
curl http://localhost:8000/github.com/new/package/@v/list
```

> **注意**：Python HTTP Server 是无状态的，新文件解压后立即可用，无需重启服务。

---

## 4. 版本管理最佳实践

### 4.1 使用 Git Tag 锚定版本

每次向内网发布新版本前，务必打 Tag：

```bash
git tag v1.1.0
git push origin v1.1.0
```

### 4.2 更新 VERSION 文件

```bash
echo "v1.1.0" > VERSION
git add VERSION
git commit -m "chore: bump version to v1.1.0"
```

### 4.3 记录 CHANGELOG

在 `CHANGELOG.md` 中记录本次变更的依赖列表，便于审计和回滚：

```markdown
## [v1.1.0] - 2026-01-28
### Added
- github.com/new/package v1.2.3
### Upgraded
- github.com/gin-gonic/gin v1.9.1 → v1.10.0
```

---

## 5. 回滚

如果新引入的依赖导致内网构建失败：

### 外网侧
```bash
git revert HEAD
git tag v1.1.1
```

### 内网侧
重新应用上一个稳定版本的全量包，或者手动删除问题模块的 zip 文件。

---

## 6. 常见问题

**Q: 增量包里的文件路径是相对路径还是绝对路径？**
A: 相对路径。解压时请确保 `cd` 到仓库根目录（如 `/opt/go-module-mirror`）。

**Q: 如果增量包很大怎么办？**
A: 检查是否有不必要的依赖被引入。Go 的依赖树可能很深，一个顶层包可能带来几十个间接依赖。可以使用 `go mod graph` 分析依赖链。

**Q: 可以自动化这个流程吗？**
A: 可以。在外网侧编写 CI 流水线，监听 Git 变更，自动打包并推送到内部制品库。内网侧定时拉取。具体实现取决于您的 CI 基建。
