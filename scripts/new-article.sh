#!/bin/bash
# ===========================================
# new-article.sh - テンプレートから記事を作成
# ===========================================
# Usage: ./scripts/new-article.sh [slug] [type]
#   slug: 記事のスラッグ（URLの一部になる）
#   type: tech または idea（デフォルト: tech）
# ===========================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
TEMPLATES_DIR="$ROOT_DIR/templates"
ARTICLES_DIR="$ROOT_DIR/articles"

# 引数の処理
SLUG="${1:-}"
TYPE="${2:-tech}"

# スラッグが指定されていない場合は対話式で取得
if [ -z "$SLUG" ]; then
    read -p "📝 記事のslug（URLになる部分）: " SLUG
fi

# スラッグのバリデーション
if [[ ! "$SLUG" =~ ^[a-z0-9][a-z0-9-]*[a-z0-9]$ ]] && [[ ! "$SLUG" =~ ^[a-z0-9]$ ]]; then
    echo "❌ Error: slugは小文字英数字とハイフンのみ使用可能です"
    echo "   例: my-first-article, setup-guide-2024"
    exit 1
fi

# タイプの確認
if [ "$TYPE" != "tech" ] && [ "$TYPE" != "idea" ]; then
    read -p "📋 記事タイプ (tech/idea) [tech]: " TYPE
    TYPE="${TYPE:-tech}"
fi

# テンプレートファイルの選択
TEMPLATE_FILE="$TEMPLATES_DIR/article-$TYPE.md"
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo "❌ Error: テンプレートが見つかりません: $TEMPLATE_FILE"
    exit 1
fi

# 出力ファイルパス
OUTPUT_FILE="$ARTICLES_DIR/$SLUG.md"

# 既存ファイルの確認
if [ -f "$OUTPUT_FILE" ]; then
    echo "❌ Error: 記事は既に存在します: $OUTPUT_FILE"
    exit 1
fi

# articlesディレクトリがなければ作成
mkdir -p "$ARTICLES_DIR"

# テンプレートをコピー
cp "$TEMPLATE_FILE" "$OUTPUT_FILE"

echo "✅ 記事を作成しました: $OUTPUT_FILE"
echo ""
echo "次のステップ:"
echo "  1. $OUTPUT_FILE を編集"
echo "  2. make preview でプレビュー確認"
echo "  3. published: true に変更して公開"
echo "  4. make publish で Zenn にデプロイ"
