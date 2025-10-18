# conotify.sh

`conotify.sh` は、現在のグローバルIPアドレスをConoHa DNSのAレコードに自動で設定するシェルスクリプトです。自宅サーバーなど、IPアドレスが動的に変わる環境で、特定のドメイン名で常にアクセスできるようにするために便利です。

## 概要

このスクリプトは、現在のグローバルIPアドレスを複数の外部サービスから取得し、ConoHa DNS APIを介して指定されたドメインのAレコードを更新します。レコードが存在しない場合は新規に作成し、既に存在する場合はその値を更新します。

自宅にWireGuard VPNサーバーを立てている場合など、外出先から自宅のネットワークに接続する際に固定のドメイン名を使えるようになります。

## 要件

*   [conoha-dns](https://github.com/haturatu/conoha-dns)
*   `curl`
*   `bash`

`conoha-dns` がインストールされていない場合は、まず先にインストールしてください。

```bash
# conoha-dns のインストール（例）
git clone https://github.com/haturatu/conoha-dns
cd conoha-dns
pip install -e .
```

また、`conoha-dns` の認証設定が完了している必要があります。詳細は `conoha-dns` のドキュメントを参照してください。

## 使い方

スクリプトを実行可能にします。

```bash
chmod +x conotify.sh
```

以下の形式でスクリプトを実行します。

```bash
./conotify.sh <ドメイン名> <サブドメイン名>
```

### 例

-   `www.example.com` のAレコードを更新する場合:

    ```bash
    ./conotify.sh example.com www
    ```

-   ルートドメイン (`example.com`) のAレコードを更新する場合:

    サブドメインとして `@" を指定します。

    ```bash
    ./conotify.sh example.com "@"
    ```

## cronでの定期実行

IPアドレスの変更を自動的に反映させるために、cronジョブとして登録することをお勧めします。

例えば、10分ごとに実行する場合は、以下のように `crontab -e` で設定します。
この場合、環境変数 `PATH` に `conoha-dns` のパスが含まれていることを確認してください。  

```cron
*/10 * * * * /path/to/conotify.sh example.com www >> /var/log/conotify.log 2>&1
```

*`/path/to/conotify.sh` はスクリプトの絶対パスに置き換えてください。*
*`example.com` と `www` はご自身のドメインに合わせて変更してください。*

## 注意事項

-   このスクリプトを使用するドメインは、あなたが特定されにくいように、外部にサービスを公開していないプライベートなものを使用することを推奨します。
-   スクリプト内で使用しているIPアドレス取得サービスは、予告なく変更または停止される可能性があります。

## ライセンス

This project is licensed under the BSD 3-Clause License.
