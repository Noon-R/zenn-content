# 📝 Zenn Content Management

Zenn への記事・本を管理するリポジトリです。  
複数プロジェクトの開発ドキュメントを一元管理し、Zenn に投稿できます。

## 🚀 クイックスタート

### 1. 初期セットアップ

```bash
# リポジトリをクローン
git clone https://github.com/YOUR_USERNAME/zenn-content.git
cd zenn-content

# 依存関係インストール & Zenn CLI 初期化
make setup
```

### 2. Zenn と GitHub を連携

1. [Zenn](https://zenn.dev) にログイン
2. [デプロイ設定](https://zenn.dev/dashboard/deploys) を開く
3. 「リポジトリを連携する」をクリック
4. このリポジトリを選択

> ⚠️ 連携できるリポジトリは最大2つです

### 3. 記事を書いて公開

```bash
# 新規記事を作成
make new-article

# プレビューで確認
make preview

# 公開（git push）
make publish
```

---

## 📁 ディレクトリ構造

```
zenn-content/
├── articles/           # 記事（.md）
├── books/              # 本（複数章）
│   └── book-slug/
│       ├── config.yaml
│       └── *.md
├── images/             # 画像
├── templates/          # テンプレート
├── scripts/            # 便利スクリプト
├── .github/workflows/  # CI/CD
├── Makefile            # コマンド集
└── package.json
```

---

## 🛠️ コマンド一覧

| コマンド | 説明 |
|---------|------|
| `make setup` | 初期セットアップ |
| `make new-article` | 新規記事を対話式で作成 |
| `make new-article SLUG=xxx` | 指定slugで記事作成 |
| `make new-book SLUG=xxx` | 新規本を作成 |
| `make preview` | ブラウザでプレビュー |
| `make lint` | 文章チェック |
| `make lint-fix` | 文章チェック + 自動修正 |
| `make sync PROJECT=/path` | 外部プロジェクトから同期 |
| `make publish` | Zenn にデプロイ |
| `make list` | 記事・本の一覧表示 |

---

## 📚 複数プロジェクトからの同期

### プロジェクト側の準備

各プロジェクトに以下の構造でドキュメントを配置：

```
your-project/
├── docs/
│   └── zenn/
│       ├── setup-guide.md      # → articles/ に同期
│       ├── architecture.md     # → articles/ に同期
│       ├── books/
│       │   └── tutorial/       # → books/ に同期
│       │       ├── config.yaml
│       │       └── *.md
│       └── images/             # → images/ に同期
│           └── diagram.png
└── .zenn-sync.yaml             # 同期設定（オプション）
```

### 同期の実行

```bash
# プロジェクトからドキュメントを同期
make sync PROJECT=/path/to/your-project

# プレビューで確認
make preview

# 問題なければ公開
make publish
```

---

## ✍️ 記事の書き方

### Front Matter（必須）

```yaml
---
title: "記事タイトル"           # 60文字以内推奨
emoji: "🛠️"                     # アイキャッチ絵文字
type: "tech"                    # tech or idea
topics: ["typescript", "react"] # 5つまで
published: false                # true で公開
---
```

### よく使う記法

````markdown
# 見出し

## セクション

### サブセクション

**太字** と *斜体*

- リスト項目
- リスト項目

1. 番号付きリスト
2. 番号付きリスト

> 引用

```typescript
// コードブロック
const hello = "world";
```

:::message
メッセージボックス
:::

:::message alert
警告メッセージ
:::

:::details タイトル
折りたたみコンテンツ
:::
````

### 画像の埋め込み

```markdown
# GitHub の画像を使用（推奨）
![alt](https://github.com/YOUR_USERNAME/zenn-content/raw/main/images/example.png)

# 外部URL
![alt](https://example.com/image.png)
```

---

## 📖 本（Book）の作成

### 1. 本を作成

```bash
make new-book SLUG=my-tutorial
```

### 2. 構造

```
books/my-tutorial/
├── config.yaml    # 本の設定
├── intro.md       # はじめに
├── chapter1.md    # 第1章
├── chapter2.md    # 第2章
└── conclusion.md  # おわりに
```

### 3. config.yaml

```yaml
title: "チュートリアル"
summary: "この本の説明"
topics: ["typescript"]
published: false
price: 0  # 有料の場合は 200〜5000
chapters:
  - intro
  - chapter1
  - chapter2
  - conclusion
```

---

## 🔍 文章チェック（textlint）

### 実行

```bash
# チェックのみ
make lint

# 自動修正
make lint-fix
```

### チェック内容

- 文の長さ（150文字以内）
- 読点の数
- 漢字の連続
- ですます調の統一
- 助詞の重複

### カスタマイズ

`.textlintrc` を編集してルールを調整できます。

---

## 🔄 CI/CD（GitHub Actions）

PR や push 時に自動で以下を実行：

1. **textlint** - 文章チェック
2. **Validation** - Front matter の確認
3. **PR Comment** - 変更内容のサマリー

---

## 💡 Tips

### slug の命名規則

- 小文字英数字とハイフンのみ
- 意味のある名前をつける
- プロジェクト名をプレフィックスに（例: `myapp-setup`）

### 下書きの管理

- `published: false` で下書き保存
- GitHub に push しても Zenn には公開されない
- 準備ができたら `published: true` に変更

### 複数人での運用

- `develop` ブランチで作業
- PR を作成してレビュー
- マージで `main` に反映 → Zenn に自動デプロイ

---

## 📚 参考資料

- [Zenn CLI ガイド](https://zenn.dev/zenn/articles/zenn-cli-guide)
- [GitHub 連携](https://zenn.dev/zenn/articles/connect-to-github)
- [Markdown 記法](https://zenn.dev/zenn/articles/markdown-guide)
- [本の作成方法](https://zenn.dev/zenn/articles/zenn-book-guide)

---

## 📄 License

MIT
