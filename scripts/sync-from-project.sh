#!/bin/bash
# ===========================================
# sync-from-project.sh - 外部プロジェクトからドキュメントを同期
# ===========================================
# Usage: ./scripts/sync-from-project.sh /path/to/project
#
# 対象ファイル:
#   - PROJECT/docs/zenn/*.md → articles/
#   - PROJECT/docs/zenn/books/* → books/
#   - PROJECT/docs/zenn/images/* → images/
#
# 設定ファイル:
#   プロジェクトに .zenn-sync.yaml を置くと詳細設定が可能
# ===========================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

# 引数チェック
PROJECT_PATH="${1:-}"
if [ -z "$PROJECT_PATH" ]; then
    echo "❌ Error: プロジェクトパスを指定してください"
    echo "   Usage: $0 /path/to/project"
    exit 1
fi

# プロジェクトパスの正規化
PROJECT_PATH="$(cd "$PROJECT_PATH" 2>/dev/null && pwd)" || {
    echo "❌ Error: プロジェクトパスが見つかりません: $PROJECT_PATH"
    exit 1
}

echo "🔄 Syncing from: $PROJECT_PATH"
echo ""

# ------------------------------------------------
# 設定ファイルの読み込み
# ------------------------------------------------
CONFIG_FILE="$PROJECT_PATH/.zenn-sync.yaml"
DOCS_DIR="docs/zenn"  # デフォルト

if [ -f "$CONFIG_FILE" ]; then
    echo "📋 設定ファイルを検出: $CONFIG_FILE"
    # 簡易的なYAML読み込み（docs_dirのみ対応）
    DOCS_DIR=$(grep "^docs_dir:" "$CONFIG_FILE" 2>/dev/null | sed 's/docs_dir: *//' | tr -d '"' || echo "$DOCS_DIR")
fi

SOURCE_DIR="$PROJECT_PATH/$DOCS_DIR"

# ソースディレクトリの確認
if [ ! -d "$SOURCE_DIR" ]; then
    echo "⚠️  Warning: ドキュメントディレクトリが見つかりません: $SOURCE_DIR"
    echo ""
    echo "以下の構造でドキュメントを配置してください:"
    echo "  $PROJECT_PATH/"
    echo "  └── $DOCS_DIR/"
    echo "      ├── article-name.md    → articles/ に同期"
    echo "      ├── books/"
    echo "      │   └── book-name/     → books/ に同期"
    echo "      └── images/            → images/ に同期"
    exit 1
fi

# ------------------------------------------------
# 同期処理
# ------------------------------------------------

# 記事の同期
ARTICLES_SOURCE="$SOURCE_DIR"
ARTICLES_DEST="$ROOT_DIR/articles"

echo "📝 記事を同期中..."
mkdir -p "$ARTICLES_DEST"

ARTICLE_COUNT=0
for file in "$ARTICLES_SOURCE"/*.md; do
    if [ -f "$file" ]; then
        filename=$(basename "$file")
        cp "$file" "$ARTICLES_DEST/$filename"
        echo "   ✓ $filename"
        ((ARTICLE_COUNT++)) || true
    fi
done

if [ $ARTICLE_COUNT -eq 0 ]; then
    echo "   (記事なし)"
fi

# 本の同期
BOOKS_SOURCE="$SOURCE_DIR/books"
BOOKS_DEST="$ROOT_DIR/books"

if [ -d "$BOOKS_SOURCE" ]; then
    echo ""
    echo "📚 本を同期中..."
    mkdir -p "$BOOKS_DEST"
    
    BOOK_COUNT=0
    for book_dir in "$BOOKS_SOURCE"/*/; do
        if [ -d "$book_dir" ]; then
            book_name=$(basename "$book_dir")
            cp -r "$book_dir" "$BOOKS_DEST/"
            echo "   ✓ $book_name/"
            ((BOOK_COUNT++)) || true
        fi
    done
    
    if [ $BOOK_COUNT -eq 0 ]; then
        echo "   (本なし)"
    fi
fi

# 画像の同期
IMAGES_SOURCE="$SOURCE_DIR/images"
IMAGES_DEST="$ROOT_DIR/images"

if [ -d "$IMAGES_SOURCE" ]; then
    echo ""
    echo "🖼️  画像を同期中..."
    mkdir -p "$IMAGES_DEST"
    
    IMAGE_COUNT=0
    for file in "$IMAGES_SOURCE"/*; do
        if [ -f "$file" ]; then
            filename=$(basename "$file")
            cp "$file" "$IMAGES_DEST/$filename"
            echo "   ✓ $filename"
            ((IMAGE_COUNT++)) || true
        fi
    done
    
    if [ $IMAGE_COUNT -eq 0 ]; then
        echo "   (画像なし)"
    fi
fi

# ------------------------------------------------
# 完了
# ------------------------------------------------
echo ""
echo "✅ 同期完了!"
echo ""
echo "次のステップ:"
echo "  1. make preview で内容を確認"
echo "  2. 各記事の published: true を設定"
echo "  3. make publish で Zenn にデプロイ"
