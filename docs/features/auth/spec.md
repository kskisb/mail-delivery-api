# 認証（auth）

> **認証方式: 不透明トークン（DB保存）で確定**
> Phase 2。管理者（メール送信者）がログインしてプラットフォームを操作できるようにする。

## 目的

このアプリを操作する管理者を認証する。購読者管理・メール作成・配信などの操作は、認証済みの管理者のみ実行できる。

## スコープ

### やること（MVP）
- 管理者のサインアップ（登録）
- ログイン（認証情報の検証 → 認証トークンの発行）
- ログアウト（トークンの失効）
- 認証が必要な RPC の保護（未認証リクエストは拒否）
- パスワードのハッシュ化保存（`has_secure_password` / bcrypt）

### やらないこと（MVP外）
- パスワードリセット（メール送信を伴うため Phase 5 以降）
- メールアドレス確認（同上）
- OAuth / ソーシャルログイン
- 管理者の権限分け（ロール・admin/member 等）。当面は全員同一権限
- 多要素認証（MFA）

## 認証方式: 不透明トークン（DB保存）

ランダムな不透明トークンを発行して DB（`auth_tokens`）に保存し、以降のリクエストは HTTP ヘッダで送られたトークンをDBで引いて本人を特定する。

**採用理由:**
- 認証の骨格（発行 → 検証 → 失効）が素直にコードに落ちる
- ログアウト・トークン無効化が「レコード削除」で自然にでき、失効が確実
- JWT の落とし穴（失効の難しさ・鍵管理・有効期限設計）を避けられる
- 前提（API=Twirp / 別オリジンのNuxt SPA）と相性が良い（ヘッダ送信で完結、Cookie/CSRF 不要）

**動作の流れ:**
```
① SignUp/LogIn で email+password を検証
② ランダムトークンを生成し auth_tokens に保存、本人へ返す
③ 以降のリクエストは Authorization ヘッダでトークン送信
   → トークンをDBで引き、有効なら current_user を特定
④ LogOut で該当トークンを削除（＝失効）
```

**トークン設計:**
- 生成: `SecureRandom` 由来の推測困難なランダム文字列
- 保存: `auth_tokens.token` に一意制約 + index（検索用）
- 有効期限: `expires_at` を持ち、期限切れは無効扱い
- 送信: `Authorization: Bearer <token>` ヘッダ

## Twirp との統合方針

- Twirp の before hook もしくは `BaseHandler` の共通処理で、rack_env から `Authorization` ヘッダを取り出してトークンを検証し、`current_user` を env に載せる。
- 各 handler は `current_user` を前提にロジックを書く。未認証なら `Twirp::Error.unauthenticated` を返す。
- 認証まわりのビジネスロジックは `services/`（例: `AuthService`）に置き、handler は委譲に徹する（[アーキテクチャ方針](../../../CLAUDE.md) 準拠）。

## RPC 案（proto）

`proto/mail_delivery/auth.proto`（名前は仮）:
- `SignUp(SignUpRequest) returns (SignUpResponse)` — email, password → token
- `LogIn(LogInRequest) returns (LogInResponse)` — email, password → token
- `LogOut(LogOutRequest) returns (LogOutResponse)` — 送信されたトークンを失効（該当レコード削除）

※ proto を確定したら `buf generate` で Ruby / TypeScript を生成する。

## 検証・完了条件

- サインアップで管理者を作成でき、パスワードがハッシュ化されて保存される
- 正しい認証情報でログインするとトークンが返り、`auth_tokens` に保存される
- 認証が必要な RPC に、有効なトークンなしでアクセスすると拒否される（`unauthenticated`）
- 有効なトークン付きなら成功する
- ログアウトするとトークンが失効し、そのトークンでのアクセスが拒否される
- 期限切れトークンでのアクセスが拒否される
- RSpec で上記をカバーする
