# prefect-worker

Prefect の Process Work Pool 向け Worker Image をビルドし、Docker Hub に公開するためのリポジトリです。

## 管理するもの

このリポジトリは、次の Worker Image を Docker Hub の `mizucopo/prefect-worker` に公開します。

- Base Worker Image: Prefect 公式イメージを親にし、`gzip` コマンドと PostgreSQL 16/17/18 のクライアントツールを実行できる共通イメージ
- Process Worker Image: Base Worker Image に Docker CLI を追加した Process Work Pool 向けイメージ

Worker Image Tag は Upstream Prefect Image Tag、Worker Image の種類、必要に応じて Worker Image Revision から作ります。利用する親イメージと種類を明示し、修正版への切り替えを選べるよう、`latest` タグは公開しません。

Copier の回答値、テンプレートとの差分、安全な更新手順は [Copier運用](docs/copier.md) に記録しています。

## リリースする

通常の Worker Image Release では、`version` に Upstream Prefect Image Tag を書き、`revision` は空にします。

以下の手順や設定例をコピーして使う場合は、`x.y.z` を対象の Prefect バージョン、`X.Y` をその Upstream Prefect Image Tag の Python バージョンに置き換えてください。

```sh
printf "x.y.z-pythonX.Y\n" > version
: > revision
```

`version` には `prefect-` prefix を付けません。

同じ Upstream Prefect Image Tag と Worker Image の種類に対して修正版を再公開する場合だけ、`revision` に `r1`、`r2` のような Worker Image Revision を書きます。

```sh
printf "r1\n" > revision
```

`main` ブランチで `version`、`revision`、`images/base/Dockerfile`、`images/process/Dockerfile`、または [.github/docker-project-build.json](.github/docker-project-build.json) の既存内容が変更されると、共通の `Docker Project Release` が Worker Image を自動公開します。共通設定の初回追加や、workflow・文書のみの更新では公開しません。

open 状態の `main` 向け Pull Request では、`Docker Project Quality Checks` がビルドとスモークテストを実行します。公開入力が変わる場合は Git と Docker Hub のタグが未使用かも確認します。

手動で新規公開する場合も、未使用の `version` または `revision` を含む `main` から `Docker Project Release` を実行します。途中で失敗した公開を再開するときは、元の実行を再実行します。

## リリースで作られるもの

`version` が `x.y.z-pythonX.Y`、`revision` が空の場合、workflow は次の名前を使います。

| 種類 | 名前 |
| --- | --- |
| Worker Image Release Tag | `x.y.z-pythonX.Y` |
| Base Worker Image | `mizucopo/prefect-worker:x.y.z-pythonX.Y-base` |
| Process Worker Image | `mizucopo/prefect-worker:x.y.z-pythonX.Y-process` |

`revision` が `r1` の場合は、それぞれの末尾に `-r1` を付けます。

workflow は次の順序でリリースします。

1. Worker Image Release Tag と Worker Image Tag が未使用であることを確認する
2. Base Worker Image を build して Docker Hub に push する
3. 公開済みの Base Worker Image から Process Worker Image を build して Docker Hub に push する
4. 公開対象のソースコミットを指す annotated Git tag を作成する（採番コミットは作らない）
5. GitHub Release を作成し、対応する Worker Image の参照を書く

Docker Hub への push には repository secret の `DOCKERHUB_TOKEN` を使います。Docker Hub のユーザー名は `mizucopo` として扱います。

既存の Docker tag と Git tag は上書きしません。途中まで公開済みの場合は、同じソースコミットに紐づくイメージだけを再利用し、不足分から再開します。

## タグ計算

```sh
RELEASE_TAG="$(cat version)"
BASE_IMAGE_TAG="$(cat version)-base"
PROCESS_IMAGE_TAG="$(cat version)-process"
```

`revision` が空でない場合は、それぞれの末尾に `-${revision}` を付けます。

## ローカル検証

共通の PR 品質チェックは、イメージを公開せずローカルでも実行できます（Python 3.14、Docker Buildx、ShellCheck が必要です）。

```sh
IMAGE_REPOSITORY=mizucopo/prefect-worker python3.14 .github/scripts/docker-image-pipeline.py quality
```

## 手動ビルドの例

イメージタグ用の変数を設定します。

```sh
IMAGE_REPOSITORY="mizucopo/prefect-worker"
PREFECT_IMAGE_TAG="$(cat version)"
REVISION="$(cat revision)"
```

イメージタグを計算します。

```sh
BASE_IMAGE_TAG="${PREFECT_IMAGE_TAG}-base${REVISION:+-${REVISION}}"
PROCESS_IMAGE_TAG="${PREFECT_IMAGE_TAG}-process${REVISION:+-${REVISION}}"
```

最初に Base Worker Image をビルドします。

```sh
docker build \
  --build-arg PREFECT_IMAGE_TAG="${PREFECT_IMAGE_TAG}" \
  -t "${IMAGE_REPOSITORY}:${BASE_IMAGE_TAG}" \
  -f images/base/Dockerfile .
```

Base Worker Image では、コンテナ内で `gzip` を PATH から直接実行できます。

また、PostgreSQL 16/17/18 のクライアントツールを versioned path から実行できます。複数 version を同居させるため、PostgreSQL クライアントを使う Flow では次のパスを指定します。

| PostgreSQL | `psql` | `pg_dumpall` | `pg_dump` |
| --- | --- | --- | --- |
| 16 | `/usr/lib/postgresql/16/bin/psql` | `/usr/lib/postgresql/16/bin/pg_dumpall` | `/usr/lib/postgresql/16/bin/pg_dump` |
| 17 | `/usr/lib/postgresql/17/bin/psql` | `/usr/lib/postgresql/17/bin/pg_dumpall` | `/usr/lib/postgresql/17/bin/pg_dump` |
| 18 | `/usr/lib/postgresql/18/bin/psql` | `/usr/lib/postgresql/18/bin/pg_dumpall` | `/usr/lib/postgresql/18/bin/pg_dump` |

直前にビルドした Base Worker Image から Process Worker Image をビルドします。

```sh
docker build \
  --build-arg BASE_IMAGE="${IMAGE_REPOSITORY}:${BASE_IMAGE_TAG}" \
  -t "${IMAGE_REPOSITORY}:${PROCESS_IMAGE_TAG}" \
  -f images/process/Dockerfile .
```

公開する場合は上記の共通 release workflow を使います。

## Compose

公開済みの Process Worker Image を使い、Host Docker Daemon の Docker socket をマウントします。

```yaml
prefect-process-worker:
  image: "mizucopo/prefect-worker:x.y.z-pythonX.Y-process"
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
