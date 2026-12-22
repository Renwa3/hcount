#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Ren Watanabe
# SPDX-License-Identifier: BSD-3-Clause

import os
import rclpy
from rclpy.node import Node
from std_msgs.msg import Int32

rclpy.init()
node = Node("cmd_counter")
pub = node.create_publisher(Int32, "cmd_count", 10)

history_path = os.path.expanduser("~/.bash_history")
count = 0


def count_lines(path):
    if not os.path.exists(path):
        return 0
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        return sum(1 for _ in f)


last_lines = count_lines(history_path)


def cb():
    global count, last_lines
    current_lines = count_lines(history_path)
    if current_lines > last_lines:
        count += current_lines - last_lines
        msg = Int32()
        msg.data = count
        pub.publish(msg)
    last_lines = current_lines


def main():
    node.create_timer(0.5, cb)
    rclpy.spin(node)
