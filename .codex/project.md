# Prefect Worker Image 固有の指示

用語は `CONTEXT.md`、Worker Image Tag と公開条件は `README.md`、Copier 回答は `docs/copier.md` を参照します。

## 検証

共通の `Docker Project Quality Checks` と同じ入り口を使います。ローカルではイメージを push しません。

```sh
bash .github/scripts/install-actionlint.sh
.tools/bin/actionlint
sh tests/base-worker-image-postgresql-clients.sh
IMAGE_REPOSITORY=mizucopo/prefect-worker python3.14 .github/scripts/docker-image-pipeline.py quality
```

ビルドとスモークテストは Base Worker Image、Process Worker Image の順です。両 Dockerfile は `COPY` / `ADD` を使わず、追加の build context 入力は不要です。

## リリース方針

公開はテンプレートの `Docker Project Release` に任せます。Dockerfile、依存順序、製品固有の確認項目は `.copier-answers.yml` の `docker_project_build` に記述し、生成したワークフローや公開プログラムは個別に変更しません。

`version` は Upstream Prefect Image Tag、`revision` は任意の Worker Image Revision です。project の SemVer として採番しません。公開入力を変更しないテンプレート・文書更新では公開せず、`release:*` ラベルも不要です。
