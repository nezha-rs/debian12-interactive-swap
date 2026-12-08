#!/usr/bin/env bash
set -Eeuo pipefail

SWAPFILE="/swapfile"

fail() {
    printf '错误：%s\n' "$*" >&2
    exit 1
}

[[ $EUID -eq 0 ]] || fail '请使用 sudo 运行，例如 sudo ./setup-swap.sh'

for command_name in swapon swapoff mkswap findmnt awk; do
    command -v "$command_name" >/dev/null 2>&1 || fail "缺少命令：$command_name"
done

if [[ ! -t 0 ]]; then
    fail '此脚本需要在交互式终端中运行'
fi

printf 'Debian 12 Swap 配置\n'
printf '当前内存与 Swap 状态：\n'
free -h
printf '\n'

while true; do
    read -r -p '请输入要分配的 Swap 大小（GB，正整数）：' SWAP_GB
    if [[ "$SWAP_GB" =~ ^[1-9][0-9]*$ ]] && (( SWAP_GB <= 1024 )); then
        break
    fi
    printf '请输入 1 到 1024 之间的整数。\n'
done

if swapon --noheadings --show=NAME | awk -v path="$SWAPFILE" '$1 == path { found=1 } END { exit !found }'; then
    fail "$SWAPFILE 已经作为 Swap 启用"
fi

[[ ! -e "$SWAPFILE" ]] || fail "$SWAPFILE 已存在。为避免覆盖，脚本已退出"

available_kb="$(df -Pk / | awk 'NR == 2 { print $4 }')"
needed_kb=$((SWAP_GB * 1024 * 1024))
(( available_kb >= needed_kb )) || fail "根分区空间不足，需要约 ${SWAP_GB}GB 可用空间"

printf '\n将创建 %sGB Swap 文件：%s\n' "$SWAP_GB" "$SWAPFILE"
read -r -p '确认继续？[y/N] ' confirmation
case "${confirmation,,}" in
    y|yes) ;;
    *) printf '已取消。\n'; exit 0 ;;
esac

filesystem_type="$(findmnt -no FSTYPE --target /)"
created_file=0
cleanup() {
    status=$?
    if (( status != 0 )) && (( created_file == 1 )); then
        swapoff "$SWAPFILE" >/dev/null 2>&1 || true
        rm -f -- "$SWAPFILE"
    fi
    exit "$status"
}
trap cleanup EXIT

if [[ "$filesystem_type" == btrfs ]]; then
    command -v btrfs >/dev/null 2>&1 || fail '根分区是 Btrfs，但找不到 btrfs 命令（请安装 btrfs-progs）'
    btrfs filesystem mkswapfile --size "${SWAP_GB}G" "$SWAPFILE"
else
    fallocate -l "${SWAP_GB}G" "$SWAPFILE"
fi
created_file=1
chmod 600 "$SWAPFILE"
mkswap "$SWAPFILE" >/dev/null
swapon "$SWAPFILE"

if ! awk -v path="$SWAPFILE" '$1 == path { found=1 } END { exit !found }' /etc/fstab; then
    printf '%s none swap sw 0 0\n' "$SWAPFILE" >> /etc/fstab
fi

created_file=0
trap - EXIT
printf '\nSwap 已创建并启用，重启后会自动启用。\n'
swapon --show
free -h