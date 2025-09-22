#!/bin/bash
cd ~/llmhub

echo "🚀 Starting Git push process..."

# 1. Проверяем статус
echo "📋 Checking git status..."
git status

# 2. Создаём .gitignore если не существует
if [ ! -f .gitignore ]; then
    echo "📝 Creating .gitignore..."
    cat > .gitignore << 'EOF'
# Environment variables
backend/.env
.env
*.env

# Node modules
node_modules/
*/node_modules/
frontend/node_modules/
backend/node_modules/

# Build artifacts
dist/
build/
*/dist/
*/build/

# Logs
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Runtime data
pids
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/
*.lcov

# Dependency directories
.npm
.eslintcache

# Optional npm cache directory
.npm

# Docker
.dockerignore

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# SSL certificates
ssl/*.pem
ssl/*.key
ssl/*.crt

# Временные файлы
*.tmp
*.temp
EOF
    echo "✅ .gitignore created"
fi

# 3. Инициализация git если нужно
if [ ! -d .git ]; then
    echo "🎯 Initializing git repository..."
    git init
fi

# 4. Добавление remote если нужно
if ! git remote | grep -q origin; then
    echo "🔗 Adding remote origin..."
    git remote add origin git@github.com:becausethatbee/llmhub.git
fi

# 5. Добавляем все файлы
echo "📦 Adding files to git..."
git add .

# 6. Проверяем что добавили
echo "📋 Files to be committed:"
git status --short

# 7. Запрашиваем сообщение коммита
echo "💬 Enter commit message (or press Enter for default):"
read -r commit_message

if [ -z "$commit_message" ]; then
    commit_message="Update: $(date '+%Y-%m-%d %H:%M:%S')"
fi

# 8. Коммит
echo "💾 Creating commit..."
git commit -m "$commit_message"

# 9. Проверяем ветку и создаём main если нужно
current_branch=$(git branch --show-current)
if [ "$current_branch" != "main" ]; then
    echo "🌿 Creating main branch..."
    git branch -M main
fi

# 10. Пуш
echo "🚀 Pushing to GitHub..."
if git push -u origin main; then
    echo "✅ Successfully pushed to GitHub!"
    echo "🌐 Repository: https://github.com/becausethatbee/llmhub"
else
    echo "❌ Push failed! Check your connection and SSH keys."
    exit 1
fi

echo "🎉 Done!"
