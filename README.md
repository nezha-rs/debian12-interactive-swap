# Debian 12 交互式 Swap 配置

交互式创建并启用 `/swapfile`，启动时由 `/etc/fstab` 自动启用。运行时输入整数 GB，并在创建前确认。

## 使用

```bash
chmod +x setup-swap.sh
sudo ./setup-swap.sh
```

输入 `2` 创建 2GB，输入 `8` 创建 8GB。脚本检查 root 权限、可用空间和已有文件。对于 Btrfs 根分区，使用 `btrfs filesystem mkswapfile` 创建兼容的 Swap 文件。

如果系统没有 `btrfs` 命令，可先安装 `btrfs-progs`。脚本使用 `/swapfile`，如果该路径已经存在，需要先自行检查其内容。