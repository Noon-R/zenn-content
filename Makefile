# ===========================================
# Zenn Content Management - Makefile
# ===========================================

.PHONY: help setup preview new-article new-book lint lint-fix sync clean

# デフォルト: ヘルプ表示
help:
	@echo "=============================================="
	@echo "  Zenn Content Management Commands"
	@echo "=============================================="
	@echo ""
	@echo "Setup:"
	@echo "  make setup          - 初期セットアップ (npm install + zenn init)"
	@echo ""
	@echo "Create:"
	@echo "  make new-article    - 新規記事作成 (対話式)"
	@echo "  make new-article SLUG=my-slug TITLE=\"記事タイトル\""
	@echo "  make new-book SLUG=my-book"
	@echo ""
	@echo "Preview:"
	@echo "  make preview        - ブラウザでプレビュー (localhost:8000)"
	@echo ""
	@echo "Lint:"
	@echo "  make lint           - 文章チェック"
	@echo "  make lint-fix       - 文章チェック + 自動修正"
	@echo ""
	@echo "Sync:"
	@echo "  make sync PROJECT=/path/to/project"
	@echo "                      - 外部プロジェクトからドキュメント同期"
	@echo ""
	@echo "Publish:"
	@echo "  make publish        - git add, commit, push (mainブランチ)"
	@echo ""
	@echo "=============================================="

# ----------------------------------------
# Setup
# ----------------------------------------
setup:
	@echo "📦 Installing dependencies..."
	npm install
	@echo "🚀 Initializing Zenn..."
	npx zenn init
	@echo "✅ Setup complete!"

# ----------------------------------------
# Create Content
# ----------------------------------------
new-article:
ifdef SLUG
ifdef TITLE
	@echo "📝 Creating article: $(SLUG)"
	npx zenn new:article --slug $(SLUG) --title "$(TITLE)" --type tech
	@echo "✅ Created: articles/$(SLUG).md"
else
	@echo "📝 Creating article: $(SLUG)"
	npx zenn new:article --slug $(SLUG) --type tech
	@echo "✅ Created: articles/$(SLUG).md"
endif
else
	@echo "📝 Creating new article (interactive)..."
	@read -p "Slug (URLになる部分): " slug; \
	read -p "Title: " title; \
	read -p "Type (tech/idea) [tech]: " type; \
	type=$${type:-tech}; \
	npx zenn new:article --slug $$slug --title "$$title" --type $$type; \
	echo "✅ Created: articles/$$slug.md"
endif

new-book:
ifdef SLUG
	@echo "📚 Creating book: $(SLUG)"
	npx zenn new:book --slug $(SLUG)
	@echo "✅ Created: books/$(SLUG)/"
else
	@echo "📚 Creating new book (interactive)..."
	@read -p "Slug (URLになる部分): " slug; \
	npx zenn new:book --slug $$slug; \
	echo "✅ Created: books/$$slug/"
endif

# ----------------------------------------
# Preview
# ----------------------------------------
preview:
	@echo "👀 Starting preview server..."
	@echo "   Open: http://localhost:8000"
	npx zenn preview

# ----------------------------------------
# Lint
# ----------------------------------------
lint:
	@echo "🔍 Checking articles and books..."
	npm run lint

lint-fix:
	@echo "🔧 Fixing articles and books..."
	npm run lint:fix

# ----------------------------------------
# Sync from external project
# ----------------------------------------
sync:
ifndef PROJECT
	@echo "❌ Error: PROJECT path required"
	@echo "   Usage: make sync PROJECT=/path/to/your/project"
	@exit 1
endif
	@echo "🔄 Syncing from $(PROJECT)..."
	./scripts/sync-from-project.sh "$(PROJECT)"
	@echo "✅ Sync complete!"

# ----------------------------------------
# Publish
# ----------------------------------------
publish:
	@echo "🚀 Publishing to Zenn..."
	@read -p "Commit message: " msg; \
	git add .; \
	git commit -m "$$msg"; \
	git push origin main
	@echo "✅ Published! Check Zenn dashboard for deploy status."

# ----------------------------------------
# Utilities
# ----------------------------------------
list:
	@echo "📄 Articles:"
	@npx zenn list:articles
	@echo ""
	@echo "📚 Books:"
	@npx zenn list:books

clean:
	@echo "🧹 Cleaning..."
	rm -rf node_modules
	@echo "✅ Cleaned!"
