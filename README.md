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
3. 2回目の `eevee.png` が `(memory cache)` または `(disk cache)` になり、サーバーのログにも画像へのリクエストが出ない

キャッシュ期間は `app.py` の `SEND_FILE_MAX_AGE_DEFAULT`(秒)で変更できます。
期間内は画像を差し替えても古い画像が表示されるため、差し替えるときはファイル名を変えてください。

画像の出典: [PokeAPI/sprites](https://github.com/PokeAPI/sprites)(No.133)
