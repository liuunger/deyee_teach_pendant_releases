# Deyee 示教器发布包（GitHub 镜像）

> 本仓存放构建好的双平台交付包**元数据**。zip 超过 GitHub 普通 Git 单文件 100 MB 限制，
> 以 **GitHub Release 资产**形式提供。源码与构建脚本见主仓 `deyee_teach_pendant`。

## 最新版本

- **2026-12-08.3** → [Releases](https://github.com/liuunger/deyee_teach_pendant_releases/releases/tag/2026-12-08.3)
  - 资产：`deyee_teach_pendant_20261208.zip`（约 110 MB，Windows x64 + Linux x86_64）
  - 源提交：`40a0c5e5`（master）
  - 校验：见 `releases/2026-12-08.3/SHA256SUMS`

## 版本列表

| 版本 | 平台 | 交付方式 |
|------|------|----------|
| 2026-12-08.3 | Windows x64 + Linux x86_64 | GitHub Release 资产（zip） |
| 2026-11-19 | Windows x64 + Linux x86_64 | 仅元数据（zip 在 Gogs 发布仓） |

## 校验

下载 zip 与对应版本的 `SHA256SUMS` 放到同一目录后：

```bash
sha256sum -c SHA256SUMS
```

## 说明

- 本仓是 Gogs 发布仓的 GitHub 镜像（元数据）；大文件不走 Git 树，避免 100 MB 限制。
- 仓库为私有，需授权访问。
