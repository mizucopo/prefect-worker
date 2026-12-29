# Prefect Worker Image 固有の指示

用語は `CONTEXT.md`、Worker Image Tag と利用手順は `README.md`、公開手順は `docs/image-maintenance.md`、移行手順は `docs/worker-image-migration.md`、Copier 回答は `docs/copier.md` を参照します。

## 検証

共通の `Docker Quality Checks` と同じ入力検査とスモークテストを使います。ローカルではイメージを push しません。

```sh
bash .github/scripts/install-actionlint.sh
.tools/bin/actionlint
bash tests/docker_release_checks.sh
docker build --check .
docker build -t prefect-worker:local .
bash tests/docker_smoke.sh prefect-worker:local
```

ルートの Dockerfile は `linux/amd64` と `linux/arm64` に対応し、追加のビルド引数を必要としません。PR と公開では共通ワークフローが同じ入力検査を実行します。スモークテストでは Prefect Worker CLI、Docker CLI、gzip、PostgreSQL 16・17・18 のクライアントを確認します。

## リリース方針

公開はテンプレートの `Docker Release` に任せます。上流タグを更新するときは、`version` と Dockerfile の `ARG PREFECT_IMAGE_TAG` を Python バリアントまで一致させます。同じ上流版の改訂番号は自動採番されます。公開の可否と分類は `CONTRIBUTING.md` に従います。
