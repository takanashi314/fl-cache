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

## 開発

```sh
uv sync
uv run ruff check .
uv run ruff format .
uv run pytest
```

## デプロイ構成(Google Cloud Run)

```
PR ──> CI(テスト・コンテナの起動確認・Terraform の検証)

main にマージ ──> CI ──> イメージを Artifact Registry に登録
                     ──> トラフィック0%でデプロイ ──> 専用URLで動作確認 ──> 100%に切り替え
```

| 管理するもの | 場所 | 反映のしかた |
|---|---|---|
| Cloud Run の設定、権限、イメージの保管場所 | `infra/`(Terraform) | 人が `terraform apply` を実行 |
| アプリのバージョンとトラフィックの割合 | `.github/workflows/deploy.yml` | `main` へのマージで自動 |

動作確認に失敗すると切り替えは行われず、公開中のバージョンがそのまま残ります。

### 初回の構築

[Cloud Shell](https://shell.cloud.google.com) など、プロジェクトのオーナー権限がある環境で実行します。

```sh
export PROJECT_ID=自分のプロジェクトID
gcloud config set project "$PROJECT_ID"

# Terraform の状態を保存するバケット
gcloud storage buckets create "gs://$PROJECT_ID-tfstate" --location asia-northeast1 \
  --uniform-bucket-level-access --public-access-prevention
gcloud storage buckets update "gs://$PROJECT_ID-tfstate" --versioning

cd infra
echo "project_id = \"$PROJECT_ID\"" > terraform.tfvars
terraform init -backend-config="bucket=$PROJECT_ID-tfstate"
terraform plan -out plan.tfplan
terraform apply plan.tfplan
```

- 同じ名前の Cloud Run サービスを手動で作ってある場合は、先に `gcloud run services delete fl-cache --region asia-northeast1` で消してください(URL は変わることがあります)。
- API を有効にした直後はエラーになることがあります。数分おいて `plan` からやり直してください。

最後に表示される `github_variables` の6つの値を、GitHub の Settings > Secrets and variables > Actions > **Variables** に登録します。
秘密の値ではないので、Secrets ではなく Variables で構いません。登録が済むまで、デプロイのジョブはスキップされます。

登録後、GitHub の Actions > Deploy > Run workflow で初回のデプロイを実行します。以後は `main` へのマージで自動的に実行されます。

### ロールバック

```sh
gcloud run revisions list --service fl-cache --region asia-northeast1
gcloud run services update-traffic fl-cache --region asia-northeast1 --to-revisions リビジョン名=100
```

### Cloud Run の設定を変えるとき

`infra/` を編集して `terraform apply` すると、新しい設定のリビジョンができます。
トラフィックは今のリビジョンに固定されているので、続けて Deploy ワークフローを実行すると切り替わります。

デプロイ後の `terraform plan` には、設定を変えていなくても `revision = "..." -> null` という差分が出ます。
次のリビジョン名を自動で付け直すためのもので、問題ありません。

### 削除

```sh
cd infra && terraform destroy
```
