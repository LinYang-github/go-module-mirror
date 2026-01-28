# 离线环境部署指南

本文档指导如何打包本镜像仓库，并在隔离的内网环境（Air-gapped Environment）中正确配置和使用。

## 1. 准备传输包（外网侧）

为了确保传输包尽可能小且“纯净”，建议在**全新的 Clone** 中进行打包，或者严格执行清理。

### 推荐打包步骤

1. **克隆仓库**（或清理现有仓库）：
   ```bash
   # 确保没有残留的解压源码，只包含 zip 包
   # 注意：Go Module 解压的文件通常是只读的，普通清理可能会遇到 Permission denied
   # 如果遇到权限问题，请使用 sudo 运行
   sudo git clean -xdf -e pkg/mod/cache
   ```

2. **创建压缩包**：
   ```bash
   # 假设你在仓库根目录的上级目录
   tar -zcvf go-module-mirror-v1.0.0.tar.gz go-module-mirror/
   ```

3. **刻盘/传输**：将 `.tar.gz` 文件复制到物理介质或通过安全通道传输至内网。

---

## 2. 部署与配置（内网侧）

### 安装步骤

1. **解压**：
   将压缩包解压到内网机器的任一位置，建议路径不包含特殊字符或空格。
   ```bash
   tar -zxvf go-module-mirror-v1.0.0.tar.gz -C /opt/
   # 现在路径为 /opt/go-module-mirror
   ```

2. **权限检查（关键）**：
   Go 第一次构建时会自动将 cache 中的 zip 包解压到同级目录。
   **因此，使用该镜像的系统用户必须对 `pkg/mod` 目录拥有【写权限】**。
   ```bash
   chmod -R 755 /opt/go-module-mirror/pkg/mod
   ```

### 环境变量配置

在构建脚本或用户的 shell 配置文件（如 `.bashrc`）中设置：

```bash
# 1. 禁用 GOPROXY (强制走本地)
export GOPROXY=off

# 2. 指定 GOMODCACHE 为我们的镜像目录
export GOMODCACHE=/opt/go-module-mirror/pkg/mod

# 3. 禁用 GOSUMDB (防止尝试联网校验 sum)
export GOSUMDB=off
```

### Windows 环境配置

PowerShell:
```powershell
$env:GOPROXY = "off"
$env:GOMODCACHE = "C:\path\to\go-module-mirror\pkg\mod"
$env:GOSUMDB = "off"
```

---

## 3. 验证部署

进入任意一个内网项目的目录，尝试构建：

```bash
cd /path/to/my-project
go build .
```

- **正常现象**：控制台可能会输出 `go: extracting ...`（正在解压 zip），随后构建成功。
- **错误排查**：
    - `permission denied`: 检查 `GOMODCACHE` 目录是否有写权限。
    - `checksum mismatch`: 检查 `go.sum` 是否与外网一致，确保传输过程文件未损坏。
    - `dial tcp ... i/o timeout`: 检查是否忘记设置 `GOPROXY=off` 或 `GOSUMDB=off`。

---

## 4. 常见问题 (FAQ)

**Q: 为什么构建时会修改镜像目录？**
A: 本仓库采用 "Zip-Only" 策略以节省体积。Go 需要源码才能编译，因此它会按需自动解压 Zip 包到 `pkg/mod` 下。这是 Go 命令的标准行为。

**Q: CI Runner 每次都是临时容器怎么办？**
A: 可以在 CI 流水线的第一步，将镜像目录 `cp` 到当前 Workspace，或者将宿主机的镜像目录挂载进容器（需挂载为可读写 RW）。

**Q: 为什么 git clean 会报错 Permission denied？**
A: Go 将下载的模块文件默认设置为只读（Rx）。如果不使用 `sudo`，git clean 无法删除这些已解压的只读文件。请使用 `sudo git clean` 或手动 `chmod` 后再删。

---

## 5. 进阶：搭建内网 GOPROXY 服务（多人共享）

如果内网开发人员较多，不想每个人都拷贝一份镜像，可以在一台服务器上搭建**中心化的 Go Proxy 服务**。

### 原理
Go Proxy 协议本质是**静态文件下载**。我们的 `pkg/mod/cache/download` 目录结构恰好符合 GOPROXY 协议规范，只需用一个 HTTP 服务暴露它即可。

### 使用 Python 启动静态文件服务（零依赖）

在部署了镜像仓库的服务器上执行：

```bash
cd /opt/go-module-mirror/pkg/mod/cache/download
python3 -m http.server 8000 --bind 0.0.0.0
```

> **提示**：
> - `8000` 是端口号，可自定义。
> - `--bind 0.0.0.0` 允许局域网内其他机器访问。
> - 如需后台运行，请使用 `nohup ... &` 或 `systemd` 管理。

### 开发者客户端配置

内网开发者只需设置 `GOPROXY` 指向该服务地址：

```bash
# 假设服务器 IP 为 192.168.1.100
export GOPROXY=http://192.168.1.100:8000
export GOSUMDB=off
```

**Windows (PowerShell):**
```powershell
$env:GOPROXY = "http://192.168.1.100:8000"
$env:GOSUMDB = "off"
```

之后运行 `go build` 时，Go 会自动从该 HTTP 服务下载依赖，无需在每台开发机上存放完整镜像。

### 生产环境建议

- **Nginx/Caddy**：如果需要更高的并发能力或 HTTPS 支持，建议替换 Python 自带方案为专业 Web 服务器。
- **自启动**：使用 `systemd` 或 `supervisor` 将服务配置为开机自启。
