# 認証（auth） ER図

> **認証方式: 不透明トークン（DB保存）で確定**（[spec.md](spec.md) 参照）

## 構成

`users`（管理者）が複数の `auth_tokens` を持つ。ログイン毎にトークンを発行し、ログアウトで該当トークンを削除して失効させる。

```mermaid
erDiagram
    users ||--o{ auth_tokens : "has many"

    users {
        bigint id PK
        string email UK "一意・ログインID"
        string password_digest "bcryptハッシュ（has_secure_password）"
        datetime created_at
        datetime updated_at
    }

    auth_tokens {
        bigint id PK
        bigint user_id FK "所有する管理者"
        string token UK "ランダム生成・一意制約 + 検索用index"
        datetime expires_at "有効期限（期限切れは無効扱い）"
        datetime created_at
        datetime updated_at
    }
```

## 補足

- `users.password_digest`: `has_secure_password` により bcrypt でハッシュ化して保存。平文パスワードは保持しない。
- `auth_tokens.token`: `SecureRandom` 由来の推測困難な文字列。一意制約と検索用 index を張る。
- 複数トークンを許容する設計（1ユーザーが複数端末でログインできる）。全端末ログアウトは該当ユーザーのトークン全削除で実現。
- 期限切れトークンの掃除は、当面はアクセス時の有効性チェックで対応。定期削除が必要になれば Sidekiq の定期ジョブを検討（Phase 5 以降）。
