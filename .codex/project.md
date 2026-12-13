# Prefect Worker Image 固有の指示

用語は `CONTEXT.md`、Worker Image Tag と公開・移行手順は `README.md`、Copier 回答は `docs/copier.md` を参照します。

## 検証

共通の `Docker Project Quality Checks` と同じ入り口を使います。ローカルではイメージを push しません。

```sh
bash .github/scripts/install-actionlint.sh
.tools/bin/actionlint
IMAGE_REPOSITORY=mizucopo/prefect-worker python3.14 .github/scripts/docker-image-pipeline.py quality
```

ルートの Dockerfile は Linux/amd64 の Worker Image をビルドします。`COPY` や `ADD` を使わないため、追加の build context 入力は不要です。ビルド後の検証は Prefect Worker CLI、Docker CLI、gzip、PostgreSQL 16・17・18 のクライアントを対象とします。

## リリース方針

公開はテンプレートの `Docker Project Release` に任せます。ルートの Dockerfile、ビルド引数、製品固有の検証は、このリポジトリの `.github/docker-project-build.json` に定義します。Copier の更新時はこのファイルを保持し、共通ワークフローと公開プログラムを更新します。

`version` は Python バリアント付きの Upstream Prefect Image Tag です。同じ上流版の改訂番号は自動採番されます。公開の可否と分類は `CONTRIBUTING.md` に従います。
