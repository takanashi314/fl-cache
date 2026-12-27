# fl-cache
Flaskにおけるキャッシュ学習

画像を1枚表示し、その画像をブラウザにキャッシュさせるページです。

## 起動

```sh
docker build -t fl-cache .
docker run --rm -p 5000:5000 fl-cache
```

Dockerを使わない場合:

```sh
uv run flask run
```

http://localhost:5000 を開きます。

## キャッシュの確認

1. 開発者ツールの Network タブを開く(「Disable cache」はオフ)
2. ページを開き、「もう一度開く」リンクをクリックする
3. 2回目の `cat.svg` が `(memory cache)` または `(disk cache)` になり、サーバーのログにも画像へのリクエストが出ない

キャッシュ期間は `app.py` の `SEND_FILE_MAX_AGE_DEFAULT`(秒)で変更できます。
期間内は画像を差し替えても古い画像が表示されるため、差し替えるときはファイル名を変えてください。

## デプロイ(Google Cloud Run)

[Cloud Shell](https://shell.cloud.google.com) で実行します。`PROJECT_ID` は自分のプロジェクトIDに置き換えてください。

```sh
gcloud config set project PROJECT_ID
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

# ビルド用のサービスアカウントに権限を付ける(反映まで数分かかることがある)
PROJECT_NUMBER=$(gcloud projects describe "$(gcloud config get-value project)" --format='value(projectNumber)')
gcloud projects add-iam-policy-binding "$(gcloud config get-value project)" \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role=roles/run.builder

git clone https://github.com/takanashi314/fl-cache.git
cd fl-cache
gcloud run deploy fl-cache --source . --region asia-northeast1 --allow-unauthenticated --max-instances 1
```

`--allow-unauthenticated` を付けると、URLを知っている人は誰でも見られます。
削除するとき: `gcloud run services delete fl-cache --region asia-northeast1`
