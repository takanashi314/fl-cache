import os

# Cloud Run は待ち受けるポートを環境変数 PORT で渡してくる
bind = f"0.0.0.0:{os.environ.get('PORT', '5000')}"

# 台数は Cloud Run が増減させるので、1コンテナ1プロセスにしてスレッドで並行処理する。
# threads は infra/main.tf の max_instance_request_concurrency と揃える。
workers = 1
threads = 8

# Cloud Run はリクエストログを自動で記録するので、それ以外の環境でだけ出力する
accesslog = None if "K_SERVICE" in os.environ else "-"

# 実行ユーザーのホームに書き込む管理用ソケットは使わない
control_socket_disable = True
