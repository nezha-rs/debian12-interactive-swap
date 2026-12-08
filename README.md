# Debian 12 交互式 Swap 配置

交互式创建并启用 `/swapfile`，启动时由 `/etc/fstab` 自动启用。运行时输入整数 GB，并在创建或替换前确认。已有 Swap 文件会先提示，只有确认后才会关闭并替换。

## 使用

```bash
chmod +x setup-swap.sh
sudo ./setup-swap.sh
```

输入 `2` 创建 2GB，输入 `8` 创建 8GB。脚本检查 root 权限和可用空间。替换正在使用的 `/swapfile` 时会先执行 `swapoff`。对于 Btrfs 根分区，使用 `btrfs filesystem mkswapfile` 创建兼容的 Swap 文件。

如果系统没有 `btrfs` 命令，可先安装 `btrfs-progs`。脚本仅替换 `/swapfile`，确认替换前请确保该文件可被删除。
