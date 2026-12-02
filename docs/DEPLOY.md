# デプロイ手順（Cloudflare ＋ Lightsail ＋ Kamal）

2 ヶ月だけ公開し、終わったら完全に撤去する前提の手順です。

## 全体の構成

```
利用者 ──HTTPS──▶ Cloudflare（ドメイン・DNS・HTTPS）
                      │ HTTPS（Origin CA 証明書）
                      ▼
               Lightsail（東京・メモリ 1GB）
                 ├ kamal-proxy（443 番で受ける）
                 ├ Rails アプリ（Docker）
                 └ PostgreSQL（Docker・外部には非公開）

画像の保存: AWS S3（今のまま） / 人間の判定: AWS Rekognition（今のまま）
デプロイ: GitHub Actions から Kamal を実行
```

| 役割 | サービス | 費用の目安 |
|---|---|---|
| ドメイン・DNS・HTTPS | Cloudflare | ドメイン代のみ（年単位） |
| アプリ・DB | Lightsail Micro（月 7 ドル） | **初めての利用なら 3 ヶ月無料** |
| 画像・人間の判定 | S3・Rekognition | 使った分だけ（ごくわずか） |
| イメージ置き場 | GitHub Container Registry | 無料 |

> **秘密情報（パスワード・鍵・証明書）は、このリポジトリに絶対に書かないこと。**
> リポジトリは公開されています。秘密情報はすべて GitHub の Secrets に登録します。

---

## 0. 最初に：請求のアラートを設定する

無料期間の勘違いによる請求に、すぐ気づけるようにします。

1. AWS の管理画面で **Billing and Cost Management → Budgets → Create budget**
2. 「Zero spend budget（請求が 1 セントでも発生したら通知）」を選び、自分のメールアドレスを登録

---

## 1. Cloudflare：ドメインを買って HTTPS を用意する

### 1-1. ドメインを購入する
1. Cloudflare のアカウントを作る
2. **Domain Registration → Register Domains** でドメインを購入する
   - 購入すると、DNS の設定（ゾーン）が自動で作られる
   - **自動更新（Auto-renew）は 2 ヶ月後の撤去時にオフにする**（「8. 撤去」を参照）

### 1-2. HTTPS の設定
1. 購入したドメインを選び、**SSL/TLS → Overview** で暗号化モードを **Full (strict)** にする
   - Cloudflare ⇔ サーバーの間も、正しい証明書で暗号化する設定。`Flexible` にすると、その区間が暗号化されないので使わない
2. **SSL/TLS → Edge Certificates** で **Always Use HTTPS** をオンにする

### 1-3. サーバー用の証明書（Origin CA 証明書）を作る
1. **SSL/TLS → Origin Server → Create Certificate**
2. 「Generate private key and CSR with Cloudflare」のまま、ホスト名が `ドメイン` と `*.ドメイン` になっていることを確認して作成
3. 表示される 2 つを、それぞれメモ帳などに一時的に保存する
   - **Origin Certificate**（`-----BEGIN CERTIFICATE-----` で始まる）→ あとで `CLOUDFLARE_ORIGIN_CERT` に登録
   - **Private Key**（`-----BEGIN PRIVATE KEY-----` で始まる）→ あとで `CLOUDFLARE_ORIGIN_KEY` に登録
   - **Private Key はこの画面を閉じると二度と表示されない**
   - GitHub に登録し終わったら、一時的に保存したファイルは削除する

> この証明書は Cloudflare だけが信頼する証明書です。ブラウザが直接サーバーにアクセスしても信頼されないので、「必ず Cloudflare を通る」構成になります。

---

## 2. Lightsail：サーバーを作る

### 2-1. SSH の鍵を作る（自分の PC で）
```sh
ssh-keygen -t ed25519 -f ~/.ssh/mofu_right_lightsail -C "mofu-right deploy"
```
- `~/.ssh/mofu_right_lightsail.pub`（公開鍵）→ Lightsail に登録する
- `~/.ssh/mofu_right_lightsail`（秘密鍵）→ GitHub の `SSH_PRIVATE_KEY` に登録する。**他の場所には貼らない**

### 2-2. インスタンスを作る
Lightsail の管理画面で **Create instance**：

| 項目 | 値 |
|---|---|
| リージョン | 東京（ap-northeast-1） |
| プラットフォーム | Linux/Unix |
| ブループリント | OS Only → **Ubuntu 24.04 LTS** |
| SSH キー | 「Upload new」で 2-1 の `.pub` を登録 |
| プラン | **Micro（1GB / 月 7 ドル）**。「3 か月無料」と表示されていることを確認 |
| 名前 | `mofu-right` |

**Launch script**（作成時に 1 回だけ実行されるスクリプト）に、次を貼り付けます。

```bash
#!/bin/bash
set -eux

# メモリ 1GB では足りなくなることがあるので、2GB のスワップ（ディスクを仮のメモリとして使う）を作る
fallocate -l 2G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# Docker（Kamal が使う）と、OS のセキュリティ更新の自動適用
apt-get update
apt-get install -y docker.io unattended-upgrades
systemctl enable --now docker
usermod -aG docker ubuntu
```

### 2-3. 固定 IP を付ける
**Networking → Create static IP** で、作ったインスタンスに固定 IP を付けます。
この IP を以降「**サーバーの IP**」と呼びます。

> 固定 IP は、**インスタンスに付いていない状態だと料金がかかる**場合があります。撤去時に必ず削除します。

### 2-4. ファイアウォール
インスタンスの **Networking → IPv4 Firewall / IPv6 Firewall**：

| ルール | 設定 |
|---|---|
| SSH（22） | 残す（GitHub Actions からデプロイするため） |
| HTTP（80） | **削除**（Cloudflare とは 443 番だけで通信する） |
| HTTPS（443） | 追加。「Restrict to IP address」で **[Cloudflare の IP 範囲](https://www.cloudflare.com/ips/)だけ**を許可する |

> 443 番を Cloudflare だけに絞ると、Cloudflare を通らない直接のアクセスを防げます。

### 2-5. 接続を確認する（自分の PC で）
```sh
ssh -i ~/.ssh/mofu_right_lightsail ubuntu@サーバーのIP 'docker ps && free -h'
```
- 初回は「この接続先を信頼しますか？」と聞かれるので `yes`
- `docker ps` の表が出て、`free -h` の Swap が 2.0Gi なら OK（起動スクリプトの完了に数分かかることがある）

接続できたら、GitHub に登録する `SSH_KNOWN_HOSTS` を取り出しておきます。
```sh
ssh-keygen -F サーバーのIP -f ~/.ssh/known_hosts | grep -v '^#'
```

---

## 3. Cloudflare：ドメインをサーバーに向ける

**DNS → Records → Add record**：

| Type | Name | IPv4 address | Proxy status |
|---|---|---|---|
| A | `@` | サーバーの IP | **Proxied（オレンジの雲）** |

> Proxied にしないと Cloudflare を通らず、HTTPS もファイアウォールの制限も効かなくなります。

---

## 4. AWS：アプリ専用のアクセスキーを作る

Lightsail のサーバーには IAM ロールを付けられないので、アクセスキーを使います。
**このアプリに必要な権限だけ**を持つ専用ユーザーを作り、キーが漏れたときの被害を小さくします。

1. まず、S3 バケット（今の `AWS_S3_BUCKET_NAME`）が残っているか確認する
2. **IAM → Users → Create user**：名前 `mofu-right-app`（管理画面へのログインは不要）
3. **Add permissions → Create inline policy → JSON** に次を貼る（`バケット名` を置き換える）

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PostImages",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:PutObjectAcl", "s3:GetObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::バケット名/*"
    },
    {
      "Sid": "DetectHumans",
      "Effect": "Allow",
      "Action": "rekognition:DetectLabels",
      "Resource": "*"
    }
  ]
}
```

4. **Security credentials → Create access key**（用途は「Application running outside AWS」）
5. 表示された Access key ID と Secret access key を、GitHub に登録する（6 章）
6. **以前から使っている古いアクセスキーは、新しいキーで動くのを確認してから無効化する**

---

## 5. Google ログインの戻り先を追加する

Google Cloud Console → **APIs とサービス → 認証情報** → 使っている OAuth クライアント：

- **承認済みのリダイレクト URI** に追加：`https://ドメイン/users/auth/google_oauth2/callback`
- クライアント ID とシークレットを、GitHub に登録する（6 章）

---

## 6. GitHub：秘密情報と設定を登録する

リポジトリの **Settings → Environments → New environment** で `production` を作り、そこに登録します。

### Variables（秘密ではない設定）

| 名前 | 値 |
|---|---|
| `DEPLOY_SERVER_IP` | サーバーの IP |
| `APP_HOST` | ドメイン（例: `mofu-right.com`。`https://` は付けない） |
| `AWS_S3_BUCKET_NAME` | S3 のバケット名 |

### Secrets（秘密情報）

| 名前 | 値 |
|---|---|
| `SSH_PRIVATE_KEY` | `~/.ssh/mofu_right_lightsail` の中身（`-----BEGIN` から `-----END` の行まで全部） |
| `SSH_KNOWN_HOSTS` | 2-5 で取り出した 1 行 |
| `SECRET_KEY_BASE` | `openssl rand -hex 64` の出力 |
| `POSTGRES_PASSWORD` | `openssl rand -hex 24` の出力（URL に入れるので英数字だけにする） |
| `AWS_ACCESS_KEY_ID` | 4 章で作ったキー |
| `AWS_SECRET_ACCESS_KEY` | 4 章で作ったキー |
| `GOOGLE_CLIENT_ID` | 5 章 |
| `GOOGLE_CLIENT_SECRET` | 5 章 |
| `CLOUDFLARE_ORIGIN_CERT` | 1-3 の Origin Certificate |
| `CLOUDFLARE_ORIGIN_KEY` | 1-3 の Private Key |

> `openssl` のコマンドは自分の PC のターミナルで実行します。出力をそのまま貼り付けてください。

---

## 7. デプロイする

> ワークフローは `develop`（既定のブランチ）にマージされてから Actions タブに表示されます。

1. **Actions → Deploy（Kamal → Lightsail）→ Run workflow**
2. **初回は `setup`**（DB・proxy・アプリをまとめて起動）。2 回目以降は `deploy`
3. 終わったら `https://ドメイン` を開く

### 動作確認
- [ ] `https://ドメイン/up` に `OK` と表示される
- [ ] TOP ページが表示され、肉球が歩いている
- [ ] メールアドレスで新規登録・ログインできる
- [ ] Google でログインできる
- [ ] 動物の写真を投稿できる / 人間の写真は弾かれる
- [ ] 投稿の URL を X に貼ると、画像付きのカードが出る

---

## 8. 撤去（2 ヶ月後）

**上から順番に**行います。

### アプリ
- [ ] Actions → Deploy → **`remove`** を実行（アプリ・DB・proxy がサーバーから消える。**DB のデータも消える**）

### Lightsail（AWS）
- [ ] インスタンス `mofu-right` を削除
- [ ] **固定 IP を削除**（残すと料金がかかる場合がある）
- [ ] スナップショットを作っていれば削除

### AWS のその他
- [ ] IAM ユーザー `mofu-right-app` のアクセスキーを削除し、ユーザーも削除
- [ ] S3 バケットの画像を削除し、バケットも削除（もう使わない場合）
- [ ] 古いアクセスキー（以前から使っていたもの）も削除
- [ ] 予算アラートは、翌月の請求が 0 円なのを確認してから削除

### Cloudflare
- [ ] DNS の A レコードを削除
- [ ] SSL/TLS → Origin Server の証明書を **Revoke（失効）**
- [ ] ドメインの **Auto-renew をオフ**（オフにしないと翌年に自動で更新・請求される）

### その他
- [ ] Google Cloud Console の OAuth クライアントから、リダイレクト URI を削除（アプリをやめるならクライアントごと削除）
- [ ] GitHub の Settings → Environments → `production` を削除（Secrets もまとめて消える）
- [ ] GitHub の Packages から `mofu_right` のイメージを削除
- [ ] 自分の PC の `~/.ssh/mofu_right_lightsail`（鍵）を削除

### Fly.io（以前の環境）
- [ ] [fly.io/dashboard](https://fly.io/dashboard) にログインできたら、`mofu-right` のアプリ・DB が残っていないか確認して削除

---

## 困ったとき

| 症状 | 原因の候補 | 確認すること |
|---|---|---|
| Cloudflare の **521** エラー | サーバーに繋がらない | アプリが起動しているか（Actions で `logs`）、ファイアウォールで Cloudflare の IP を許可しているか |
| Cloudflare の **526** エラー | サーバーの証明書が正しくない | `CLOUDFLARE_ORIGIN_CERT` / `KEY` の貼り付け漏れ、SSL/TLS のモードが Full (strict) か |
| デプロイがヘルスチェックで失敗 | アプリが起動できていない | Actions で `logs` を実行してエラーを見る（DB 接続・環境変数の漏れが多い） |
| 投稿で `AccessControlListNotSupported` | S3 バケットで ACL が無効 | バケットの「オブジェクト所有者」の設定を確認する（CarrierWave が `public-read` を付けているため） |
| 急に落ちる・とても遅い | メモリ不足 | `ssh ... 'free -h; docker stats --no-stream'`。足りなければ Lightsail の 2GB プランに上げる |
