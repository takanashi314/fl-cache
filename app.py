from flask import Flask, render_template

app = Flask(__name__)

# static/ 配下のファイルをブラウザにキャッシュさせる秒数(1日)。
# レスポンスに Cache-Control: public, max-age=86400 が付く。
# 未設定だと no-cache になり、ブラウザは毎回サーバーへ確認しに来る。
app.config["SEND_FILE_MAX_AGE_DEFAULT"] = 60 * 60 * 24


@app.route("/")
def index():
    return render_template("index.html")


# デプロイ時の動作確認用。Cloud Run では末尾が z のパス(/healthz など)が
# 予約されていて使えないことがあるため、/health にしている。
@app.route("/health")
def health():
    return {"status": "ok"}
