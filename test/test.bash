#!/bin/bash
# SPDX-FileCopyrightText: 2026 Ren Watanabe
# SPDX-License-Identifier: BSD-3-Clause

set -eu

# ワークスペースとパッケージ名の設定（環境に合わせて変更してください）
ws_dir="${1:-$HOME/ros2_ws}"
pkg_name="h_count"
node_name="cmd_counter"

# ROS 2 環境の読み込みとビルド
set +u
source "/opt/ros/${ROS_DISTRO:-jazzy}/setup.bash"
cd "$ws_dir"
colcon build --packages-select "$pkg_name"
source "$ws_dir/install/setup.bash"
set -u

# 既存の .bash_history を一時退避（ローカル実行時に履歴を汚さないため）
hist="$HOME/.bash_history"
backup=$(mktemp)
log_file=$(mktemp)
had_hist=0
node_pid=""
echo_pid=""

if [ -f "$hist" ]; then
    cp "$hist" "$backup"
    had_hist=1
else
    touch "$hist"
fi

# テスト終了時の後片付け
cleanup() {
    [ -n "$node_pid" ] && kill "$node_pid" 2>/dev/null || true
    [ -n "$echo_pid" ] && kill "$echo_pid" 2>/dev/null || true
    if [ "$had_hist" -eq 1 ]; then
        mv "$backup" "$hist"
    else
        rm -f "$hist" "$backup"
    fi
    rm -f "$log_file"
}
trap cleanup EXIT

# ノード起動（初期行数 last_lines の読み込み完了を待つ）
ros2 run "$pkg_name" "$node_name" &
node_pid=$!
sleep 2

# トピック出力をバッファリングなしでログへ記録
PYTHONUNBUFFERED=1 ros2 topic echo /cmd_count > "$log_file" &
echo_pid=$!
sleep 2

# 擬似的にコマンド履歴を2回追記
echo "test_cmd_1" >> "$hist"
sleep 1.5
echo "test_cmd_2" >> "$hist"
sleep 1.5

# 監視を止めて出力を確定させる
kill "$node_pid" "$echo_pid" 2>/dev/null || true
wait "$echo_pid" 2>/dev/null || true
node_pid=""
echo_pid=""

# 出力結果の確認
cat "$log_file"
grep -q "data: 1" "$log_file"
grep -q "data: 2" "$log_file"

echo "TEST PASSED"
