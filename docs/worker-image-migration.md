# 固定タグの移行とロールバック

旧方式では、共通の `-base` と Docker CLI を追加した `-process` を別々に公開していました。現在は Docker CLI を含む単一の Worker Image を公開しています。公開済みの固定タグは上書きせず、旧タグも保持しています。

## 移行先の選び方

旧タグから `-base` や `-process` を取り除くだけでは、移行先のタグが存在しない場合があります。たとえば [`3.9.6-python3.14`](https://github.com/mizucopo/prefect-worker/releases/tag/3.9.6-python3.14) の Git タグは旧方式で使用済みでした。ワークフローは `-r1` 以降の未使用タグを選び、この上流版の単一イメージを [`3.9.6-python3.14-r1`](https://github.com/mizucopo/prefect-worker/releases/tag/3.9.6-python3.14-r1) で公開しました。

以前の固定タグには AMD64 版しかないものがあります。移行先とロールバック先の両方が対象ホストのアーキテクチャに対応していることを確認してください。

## 切り替え手順

1. 現在の固定タグを控えます。[GitHub Releases](https://github.com/mizucopo/prefect-worker/releases) で利用する単一イメージのリリースを開き、**Docker Images** 欄の `docker pull` を対象ホストで実行します。
2. 新しいイメージで Process Work Pool への接続と代表的な Flow の実行を確認します。
3. 配布先の [Compose](../README.md#compose) や構成管理で、Worker Image の指定だけを確認済みの固定タグに更新します。サービス名、Work Pool、起動コマンド、マウントは既存の設定を使います。
4. 設定を適用して Worker を再作成し、接続と Flow の実行を再確認します。

## ロールバック

不具合があれば、Worker Image の指定を控えておいた固定タグに戻します。Process Work Pool では直前の `-process` 固定タグを使います。設定を再適用して Worker を再作成し、接続と Flow の実行を確認します。

## 自動更新の再開

Release 名に `-process` を付ける更新処理は、**Docker Images** 欄の固定タグを使うように変更してから再開します。上流版の更新を自動化する場合も、`version` と `Dockerfile` の `ARG PREFECT_IMAGE_TAG` を同じ PR で更新してください。
