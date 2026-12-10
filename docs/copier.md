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
| `project_name` | `prefect-worker` | 正しい。リポジトリ名とWorker Imageの名前に一致する |
| `project_description` | `Prefect Process Work Pool向けWorker Dockerイメージ` | 正しい。READMEと管理するimageの用途に一致する |
| `project_version` | `3.8.2` | 初期生成時のSemVer回答として保持する。現在のUpstream Prefect Image Tagは `version` が正本であり、この回答から採番しない |
| `use_version_management` | `true` | 新設項目の既定値を採用する。Worker Imageの公開入力として `version` を保持する |
| `author_name` | `みず` | 正しい。MIT LICENSE の著作者名と一致する |
| `author_email` | `mizu.copo@gmail.com` | 正しい。リポジトリのcommit作者メールと一致する。このプロジェクトの公開タグの作者は GitHub Actions |
| `docker_image_name` | `prefect-worker` | 正しい。Worker Imageの公開先として設定した Docker Hub repository `mizucopo/prefect-worker` と一致する |
| `docker_registry` | `mizucopo` | 正しい。Docker Hub のnamespaceおよびログインユーザーと一致する |
| `use_aws_ecr` | `false` | 正しい。配布先は AWS ECR ではなく Docker Hub |
| `use_chrome_extension` | `false` | 正しい。Chrome Extension のsource、package、buildは存在しない |
| `use_docker` | `true` | 正しい。このリポジトリの主要成果物は単一の Worker Image |
| `use_dependabot_docker` | `false` | 正しい。Dockerfileの `FROM` imageをbuild `ARG` で指定しており、Docker Dependabotの更新対象にならない |
| `use_dependabot_github_actions` | `true` | 正しい。共通 GitHub Actions の pin 更新を監視する |
| `use_gh_actions_docker_quality` | `false` | 正しい。共通の Docker Project Pipeline を使って検査する |
| `use_gh_actions_docker_release` | `false` | 正しい。共通の Docker Project Pipeline を使って公開する |
| `use_gh_actions_docker_project_pipeline` | `true` | 共通パイプラインで単一イメージのビルド、検証、自動公開を行う |
| `docker_project_version_scheme` | `upstream-revision` | `version` は Upstream Prefect Image Tag |
| `docker_project_release_layout` | `single` | Process Work Pool 用のイメージを一つ公開する |
| `docker_project_upstream_version_format` | `semver-python` | Python バリアントを含む親イメージのタグを維持する |
| `docker_project_initial_revision_zero` | `true` | 初回は無サフィックスを検査し、占有されていれば次の未使用改訂へ進む |
| `docker_project_filter_release_push` | `true` | main への push は公開入力が変わるときだけ公開する |
| `docker_project_build` | `.copier-answers.yml` を参照 | Dockerfile、ビルド引数、スモークテスト、リリース本文を宣言し、共通処理から使う |
| `use_repo_template_policy` | `true` | 共通設定と workflow の逸脱を PR で検査する。このリポジトリにワークフロー例外はない |
| `repo_template_policy_ruleset_source` | `false` | 個人所有の採用先なので既定ブランチから起動する通知用チェックを使用。組織 Ruleset 用のソースは生成しない |
| `use_gh_actions_codeql` | `false` | 新設項目の既定値を採用する。CodeQL workflowの生成やGitHub側の設定変更は行わない |
| `use_gh_actions_release` | `false` | 正しい。GitHub Release は Docker Project Pipeline が作る |
| `use_mit_license` | `true` | 正しい。MIT LICENSEを使用している |
| `use_python` | `false` | 正しい。親imageにはPythonが含まれるが、このリポジトリ自体はPython packageやPython toolchainを管理しない |
| `use_rust` | `false` | 正しい。Rust sourceとCargo projectは存在しない |
| `use_tauri` | `false` | 正しい。Tauri applicationは存在しない |

無効なruntimeや配布機能にだけ表示される条件付き質問は、回答ファイルへ推測で追加しません。現在は `python_version`、`rust_version`、`node_version`、Chrome Extension/Tauriの各設定、AWS account/region、Chrome Extension release設定が対象外です。

Dockerfile と製品固有の検証項目はこのリポジトリで管理します。公開の順序やタグの検査は共通パイプラインに任せます。Python を実行するのは共通 CI の内部のみで、このリポジトリの製品ランタイム設定は変更しません。

## 共通ポリシーの強制範囲

`repo-template-policy` は、既定ブランチのワークフローを使って差分を通知します。ワークフローが既定ブランチに入った後の PR から動作します。これはマージを強制的に止める GitHub 管理設定ではありません。導入の判断方法は [repo-template の導入手順](https://github.com/mizucopo/repo-template/blob/main/docs/repo-template-policy-trust.md) を参照してください。

## テンプレート差分

### 解消する古い、または不要な独自差分

- `AGENTS.md`、`CONTRIBUTING.md`、PRテンプレート、`docs/agents/` は最新テンプレートを採用し、生成対象から外れた `CLAUDE.md` は削除する
- project固有の検証、release方針、設計文書への案内は、テンプレートが用意する `.codex/project.md` に記録する
- `.gitignore` は共通のAnsible runtime state除外を採用し、Docker build contextの説明は `docs/docker-build-context.md` を採用する
- `.copier-answers.yml` は現行schemaの既定値と最新 `_commit` を記録する。更新開始時とPR提出直前に `repo-template/main` を取得し、記録されたrevisionがその先端を指すことを確認する
- `.github/dependabot.yml` のDocker監視はbuild `ARG` 経由のimageを更新できないため削除し、独立したGitHub Actions監視だけをテンプレートから生成する

### `repo-template` 側へ汎用化する共通変更

Docker利用とDocker Dependabot監視を分離する共通変更は、[`repo-template` Issue #31](https://github.com/mizucopo/repo-template/issues/31) と [PR #32](https://github.com/mizucopo/repo-template/pull/32) で解消しました。このリポジトリは `use_docker: true` と `use_dependabot_docker: false` を併用し、Docker関連ファイルを維持したまま動作しない監視を生成しません。

独立したGitHub Actions監視は、[`repo-template` Issue #40](https://github.com/mizucopo/repo-template/issues/40) とPR #61で共通化されました。このリポジトリは `use_dependabot_github_actions: true` を記録し、action pin の変更だけでは公開されません。

既存の公開処理は [repo-template #242](https://github.com/mizucopo/repo-template/pull/242) で共通パイプラインに移行しました。現在は同じパイプラインの単一イメージ構成でビルド、検証、採番、公開を行います。[Docker Project Pipeline の仕様](docker-project-pipeline.md) を参照してください。

### このリポジトリに残す製品固有の内容

- `version` は Python バリアント付きの Upstream Prefect Image Tag です。`revision` は公開ワークフローが自動採番時に記録します。
- ルートの `Dockerfile` と Worker Image の検証項目を管理します。ビルド引数とスモークテストは Copier の回答に記載します。
- README と CONTEXT に記載したプロジェクトの仕様や利用方法。
