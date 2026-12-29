# Copier運用

このリポジトリは `mizucopo/repo-template` の生成物を基準にしつつ、Prefect Worker Image 固有のビルドとリリースを管理します。

## 安全な更新手順

1. 作業ツリーが clean であることを確認する
2. 次のコマンドで、記録済みの回答値を使って更新する

   ```sh
   XDG_CACHE_HOME=/private/tmp/copier-cache \
     UV_CACHE_DIR=/private/tmp/uv-cache \
     copier update --trust --defaults --vcs-ref HEAD
   ```

3. 生成差分をファイルごとに確認し、後述の固有差分を保持する
4. shell test、workflow lint、Docker build など適用可能な検証を実行する

強制的な `copier recopy` は、`version` などの固有差分を上書きするため、通常の更新には使いません。最新テンプレートの素の生成結果を確認する場合は、一時ディレクトリへ `copier copy` して比較します。

## メタデータ

`_src_path` と `_commit` は通常の回答値ではなく、Copier が更新元と適用済みrevisionを追跡するためのメタデータです。`_commit` は `copier update` によって更新します。

| 項目 | 現在値 | 判定と理由 |
| --- | --- | --- |
| `_src_path` | `git@github.com:mizucopo/repo-template.git` | 正しい。利用するテンプレートリポジトリを指す |
| `_commit` | Copierが記録するtemplate revision | 正しい。具体値は `.copier-answers.yml` を参照し、`copier update` で更新する |

## 回答値

| 項目 | 現在値 | 判定と理由 |
| --- | --- | --- |
| `accept_contributions` | `false` | 生成の既存回答を維持する。 |
| `project_name` | `prefect-worker` | 正しい。リポジトリ名とWorker Imageの名前に一致する |
| `project_description` | `Prefect Process Work Pool向けWorker Dockerイメージ` | 正しい。READMEと管理するimageの用途に一致する |
| `project_version` | `3.8.2` | 初期生成時のSemVer回答として保持する。現在のUpstream Prefect Image Tagは `version` が正本であり、この回答から採番しない |
| `author_name` | `みず` | 正しい。MIT LICENSE の著作者名と一致する |
| `author_email` | `mizu.copo@gmail.com` | 正しい。リポジトリのcommit作者メールと一致する。このプロジェクトの公開タグの作者は GitHub Actions |
| `docker_registry` | `mizucopo` | 正しい。Docker Hub のnamespaceおよびログインユーザーと一致する |
| `use_aws_ecr` | `false` | 正しい。配布先は AWS ECR ではなく Docker Hub |
| `use_chrome_extension` | `false` | 正しい。Chrome Extension のsource、package、buildは存在しない |
| `use_docker` | `true` | 正しい。このリポジトリの主要成果物は単一の Worker Image |
| `release_type` | `docker` | 共通の Docker ワークフローで AMD64・ARM64 の両方をビルド・検証する。公開条件は [CONTRIBUTING.md](../CONTRIBUTING.md#リリース分類) に従う |
| `docker_version_scheme` | `upstream-revision-python` | `version` は Python バリアント付きの Upstream Prefect Image Tag。初回は無サフィックスから検査し、使用済みなら次の未使用の改訂番号へ進む |
| `use_mit_license` | `true` | 正しい。MIT LICENSEを使用している |
| `use_python` | `false` | 正しい。親imageにはPythonが含まれるが、このリポジトリ自体はPython packageやPython toolchainを管理しない |
| `use_rust` | `false` | 正しい。Rust sourceとCargo projectは存在しない |
| `use_tauri` | `false` | 正しい。Tauri applicationは存在しない |

無効なruntimeや配布機能にだけ表示される条件付き質問は、回答ファイルへ推測で追加しません。現在は `python_version`、`rust_version`、`node_version`、Chrome Extension/Tauriの各設定、AWS account/region、Chrome Extension release設定が対象外です。

## 固有差分の維持

- 製品固有の検証、公開方針、設計文書への案内は `.codex/project.md` に記録します。
- ビルド・公開条件と検証は [イメージのビルド・保守](image-maintenance.md) を確認します。
- 生成ファイルの共通差分は上流 repo-template から取り込み、製品の Dockerfile、版、検証スクリプトを保持します。
- `repo-template-policy-target.yml` は `pull_request_target` で既定ブランチ側の共通検査を実行します。[導入手順](https://github.com/mizucopo/repo-template/blob/main/docs/repo-template-policy-trust.md) に従い、更新後の PR の検査結果を確認します。
