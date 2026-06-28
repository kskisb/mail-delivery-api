# base-setup

開発基盤の構築。アプリ機能の実装に入る前に必要な環境・ツールを整える。

## タスク

### 1. DB接続確認
- `docker compose up`でPostgreSQLコンテナが起動すること
- `rails db:create`が通ること

### 2. RSpec / FactoryBot 導入
- `rspec-rails`・`factory_bot_rails`をGemfileに追加
- `rails generate rspec:install`で初期設定
- サンプルspecが通ることを確認

### 3. Twirp 導入
- `twirp`gemをGemfileに追加
- proto生成ツール（`buf`）のセットアップ
- サンプルのサービス定義（.proto）を作成しコード生成が通ることを確認
- 生成したサービスにリクエストを送り疎通確認

### 4. CORS設定
- `rack-cors`をGemfileに追加
- 開発環境ではすべてのオリジンを許可する設定

### 5. RuboCop 導入（任意）
- `rubocop-rails`・`rubocop-rspec`をGemfileに追加
- `.rubocop.yml`でプロジェクトのルールを設定

## 完了条件
- `docker compose up`でRails・PostgreSQL・Redisが起動する
- `bundle exec rspec`が通る
- TwirpサービスにリクエストしてレスポンスがHTTP 200で返る
