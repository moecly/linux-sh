#!/bin/bash
set -e  # 任何命令出错就立即停止

SWAPFILE="/swapfile"
SIZE_MB=8192  # 8GB

echo "==> 1/5 停用旧 swap 文件..."
sudo swapoff "$SWAPFILE" 2>/dev/null || true

if [ -f "$SWAPFILE" ]; then
    echo "==> 删除旧文件..."
    sudo rm -f "$SWAPFILE"
fi

echo "==> 2/5 创建新文件并关闭 CoW..."
sudo touch "$SWAPFILE"
sudo chattr +C "$SWAPFILE"

echo "==> 3/5 写入 ${SIZE_MB}MB 数据（可能需要几十秒）..."
sudo dd if=/dev/zero of="$SWAPFILE" bs=1M count="$SIZE_MB" status=progress

echo "==> 4/5 设置权限并格式化..."
sudo chmod 600 "$SWAPFILE"
sudo mkswap "$SWAPFILE"

echo "==> 5/5 启用 swap..."
sudo swapon "$SWAPFILE"

echo "==> 完成！当前 swap 状态："
swapon --show
