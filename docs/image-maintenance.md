# イメージのビルド・保守

## リリースする

上流版を更新する PR では、`version` と `Dockerfile` の `ARG PREFECT_IMAGE_TAG` に、Python バリアントを含む同じ Prefect 公式イメージのタグを指定します。同じ上流版の修正では、ワークフローが次の改訂を採番します。公開する PR には [CONTRIBUTING.md](../CONTRIBUTING.md#リリース分類) に従って分類ラベルを付け、理由を本文に記載してください。

`main` へ最後に squash merge した PR に分類ラベルがあれば、[Docker Release](../.github/workflows/docker-release.yml) が採番、ビルド、検証、公開を実行します。公開が中断した場合は元の実行を再実行します。ワークフローは検証が完了した安定版だけを `latest` に昇格し、古い実行の再開時も新しい `latest` を保持します。

## ローカル検証

Docker Buildx と ShellCheck を用意し、リポジトリのルートで実行します。ホストのアーキテクチャに合わせてビルドし、ネットワークを遮断したコンテナで Docker CLI、Prefect Worker CLI、gzip と PostgreSQL クライアントを確認します。

```sh
bash tests/docker_release_checks.sh
docker build --check .
docker build -t prefect-worker:local .
bash tests/docker_smoke.sh prefect-worker:local
```

## 関連手順

- [Copier の設定と更新](copier.md)
