# backend

## 開発フェーズ
- Phase 1：基盤構築（Rails環境確認・RSpec/FactoryBot導入・Twirp導入と最初のproto定義）
- Phase 2：認証（ユーザー登録・ログイン・JWT認証）
- Phase 3：購読者管理（購読者のCRUD・購読解除トークン）
- Phase 4：メール（キャンペーン）作成（キャンペーンモデルのCRUD）
- Phase 5：送信スケジューリングと配信（Sidekiqジョブ・LetterOpenerプレビュー）
- Phase 6：送信結果確認（送信ログ・ステータス管理）

## 開発フロー
- Phase 1のみバックエンド→フロントエンドの順で開発する
- Phase 2以降はバックエンドに集中する
- 機能単位で開発を進める前に`docs/features/`配下にドキュメントを作成する
  - `er.md`: その機能に関わるER図（Mermaid記法）
  - `spec.md`: 開発する機能・要件のまとめ
- ドキュメントを作成・更新してから実装に入ること
