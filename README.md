# hcount

![test](https://github.com/Renwa3/h-count/actions/workflows/test.yml/badge.svg)

別ターミナルで実行されたコマンドの回数をリアルタイムにカウントし、ROS 2 のトピックとしてパブリッシュするパッケージです。

## 概要

本パッケージのノード `cmd_counter` は、ホームディレクトリにある `~/.bash_history` の行数を 0.5 秒ごとに監視します。別ターミナルで新しいコマンドが実行され履歴ファイルに行が追加されると、増加分をカウントアップして `/cmd_count` トピックに送信します。

履歴ファイルの中身（コマンド文字列）自体は読み取らず**行数のみ**を数えるため、コマンドに含まれるパスワードやトークンなどの機密情報がトピックへ流出することなく、作業量の計測や操作回数のモニタリングに利用できます。

## ノード・トピック仕様

| 項目 | 内容 |
| --- | --- |
| パッケージ名 | `hcount` |
| ノード名 | `cmd_counter` |
| トピック名 | `/cmd_count` |
| メッセージ型 | `std_msgs/msg/Int32` |
| 監視周期 | 0.5 秒（2 Hz） |

## 動作確認環境

* Ubuntu 24.04 LTS
* ROS 2 Jazzy Jalisco
* Python 3.12

※ Python 標準ライブラリ（`os`）と ROS 2 標準パッケージ（`rclpy`, `std_msgs`）のみを使用しているため、追加の外部パッケージのインストールは不要です。

## インストール

ROS 2 のワークスペース（例：`~/ros2_ws/src`）にリポジトリをクローンし、ビルドします。

```bash
$ cd ~/ros2_ws/src
$ git clone https://github.com/Renwa3/hcount.git
$ cd ~/ros2_ws
$ colcon build --packages-select hcount
$ source install/setup.bash
```

## 使い方

3つのターミナルを開いて実行します。

### 1. ノードを起動する（ターミナル 1）

```bash
$ source ~/ros2_ws/install/setup.bash
$ ros2 run hcount cmd_counter
```

### 2. トピックの出力を確認する（ターミナル 2）

```bash
$ source ~/ros2_ws/install/setup.bash
$ ros2 topic echo /cmd_count
```

### 3. 別ターミナルでコマンドを実行する（ターミナル 3）

Bash は初期設定ではターミナル終了時まで履歴ファイルに書き込まないため、最初に以下のコマンドを実行して履歴の即時反映を有効にします。

```bash
$ export PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
```

その後、任意のコマンド（`ls`、`pwd`、`date` など）を実行するたびに、ターミナル 2 の出力が以下のようにカウントアップされます。

```text
data: 1
---
data: 2
---
data: 3
---
```

## 著作権とライセンス
- このソフトウェアパッケージは、3条項BSDライセンスの下、再頒布および使用が許可されます。
- © 2026 Ren Watanabe
