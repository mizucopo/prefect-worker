# prefect-worker

Prefect の Process Work Pool 向け Worker Image を Docker Hub の `mizucopo/prefect-worker` に公開します。Worker Image には、Prefect 公式イメージに加えて Docker CLI、gzip、PostgreSQL 16・17・18 のクライアントツールが含まれます。

`linux/amd64` と `linux/arm64` をサポートします。両方に対応したタグでは、Docker がホストに合うイメージを選びます。以前に公開された固定タグには AMD64 版しかないものがあります。

## 公開タグ

GitHub Release に記載された固定タグを使います。Git タグ、GitHub Release のイメージ参照、Docker Hub の固定タグは同じ公開版を指します。

| 公開 | Docker Hub のタグ例 |
| --- | --- |
| 上流版の初回 | `3.9.6-python3.14` |
| 同じ上流版の改訂 | `3.9.6-python3.14-r1`、`3.9.6-python3.14-r2` |
| 検証済みの最新安定版 | `latest` |

`3.9.6-python3.14` の Git タグは旧方式で公開済みです。この上流版を単一イメージに移行するときは、`3.9.6-python3.14-r1` 以降の未使用タグをワークフローが選びます。公開済みの固定タグは上書きせず、過去の `-base` と `-process` タグも保持します。

## リリースする

上流版を更新する PR では、`version` と `Dockerfile` の `ARG PREFECT_IMAGE_TAG` に、Python バリアントを含む同じ Prefect 公式イメージのタグを指定します。同じ上流版の修正では、ワークフローが次の改訂を採番します。公開する PR には [CONTRIBUTING.md](CONTRIBUTING.md#リリース分類) に従って分類ラベルを付け、理由を本文に記載してください。

`main` へ最後に squash merge した PR に分類ラベルがあれば、[Docker Release](.github/workflows/docker-release.yml) が採番、ビルド、検証、公開を実行します。公開が中断した場合は元の実行を再実行します。ワークフローは検証が完了した安定版だけを `latest` に昇格し、古い実行の再開時も新しい `latest` を保持します。

## 固定タグの移行

1. 単一イメージの GitHub Release が公開されたら、本文に記載された固定タグを取得します。対象のホストでイメージを pull し、Process Work Pool への接続と代表的な Flow の実行を確認します。
2. 配布先の Compose や構成管理にある Worker Image の指定を、確認済みの固定タグへ更新します。サービス名、Work Pool、起動コマンドとマウントは既存の設定を使います。
3. 設定を適用して Worker を再作成し、接続と Flow 実行を確認します。不具合があれば、直前の `-process` 固定タグに戻して再適用します。

Release 名から `-process` を組み立てる更新処理は、Release に記載された固定タグを扱えるようにしてから再開します。上流版の更新を自動化する場合も、`version` と `Dockerfile` の `PREFECT_IMAGE_TAG` を同じ PR で更新してください。

## ローカル検証

Docker Buildx と ShellCheck を用意し、リポジトリのルートで実行します。ホストのアーキテクチャに合わせてビルドし、ネットワークを遮断したコンテナで Docker CLI、Prefect Worker CLI、gzip と PostgreSQL クライアントを確認します。

```sh
bash tests/docker_release_checks.sh
docker build --check .
docker build -t prefect-worker:local .
bash tests/docker_smoke.sh prefect-worker:local
```

## PostgreSQL クライアント

複数のバージョンを同居させるため、Flow では対象バージョンの実行ファイルを指定します。

| PostgreSQL | `psql` | `pg_dumpall` | `pg_dump` |
| --- | --- | --- | --- |
| 16 | `/usr/lib/postgresql/16/bin/psql` | `/usr/lib/postgresql/16/bin/pg_dumpall` | `/usr/lib/postgresql/16/bin/pg_dump` |
| 17 | `/usr/lib/postgresql/17/bin/psql` | `/usr/lib/postgresql/17/bin/pg_dumpall` | `/usr/lib/postgresql/17/bin/pg_dump` |
| 18 | `/usr/lib/postgresql/18/bin/psql` | `/usr/lib/postgresql/18/bin/pg_dumpall` | `/usr/lib/postgresql/18/bin/pg_dump` |

## Compose

以下は**既存の Compose への追記例**です。`services:` の下に、既存のサービスと同じ深さで追加してください。

- 既存の Prefect Server（`prefect-server`）にヘルスチェックを設定し、Worker も同じネットワーク（`minipc`）に接続します。
- ホストの `/opt/prefect/flows` に Flow のプロジェクト（`pyproject.toml` と `uv.lock` を含む）を配置します。`/opt/prefect` を `/app` にマウントし、`/app/flows` を Worker の作業ディレクトリに指定します。
- Prefect Server に対象の Process Work Pool（`process-pool`）を用意します。

例のサービス名、`PREFECT_API_URL`、ネットワーク名、パス、Work Pool 名は環境に合わせて置き換えてください。Worker Image には公開済みの固定タグを指定し、Host Docker Daemon の Docker socket をマウントします。

```yaml
prefect-process-worker:
  image: "mizucopo/prefect-worker:3.9.6-python3.14-r1"
  restart: unless-stopped
  container_name: prefect-process-worker
  networks:
    - minipc
  depends_on:
    prefect-server:
      condition: service_healthy
  environment:
    PREFECT_API_URL: "http://prefect-server:4200/api"
  volumes:
    - /opt/prefect:/app
    - /var/run/docker.sock:/var/run/docker.sock
  working_dir: /app/flows
  command: sh -c "uv sync --frozen --no-dev && . .venv/bin/activate && prefect worker start --pool process-pool --type process"
```

起動後は Prefect UI で対象の Work Pool を開き、Worker がオンラインになっていることを確認します。必要に応じて、その Work Pool で代表的な Flow を実行し、正常に完了することを確認してください。

Copier の設定と更新手順は [Copier運用](docs/copier.md) を参照してください。
