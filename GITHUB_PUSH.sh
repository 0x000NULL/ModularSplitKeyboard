#!/bin/bash
# ModularSplitKeyboard — GitHub Push Script
# Run this after creating a GitHub repo

set -e

echo "════════════════════════════════════════════════════════════════════════════════"
echo "ModularSplitKeyboard — GitHub Push Setup"
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""

# Check if git is initialized
if [ ! -d .git ]; then
    echo "❌ Not a git repo. Run: git init"
    exit 1
fi

# Ask for GitHub username
read -p "Enter your GitHub username: " GITHUB_USER
read -p "Enter repository name (default: ModularSplitKeyboard): " REPO_NAME
REPO_NAME=${REPO_NAME:-ModularSplitKeyboard}

REPO_URL="https://github.com/$GITHUB_USER/$REPO_NAME.git"

echo ""
echo "📌 Repository URL: $REPO_URL"
echo ""

# Add remote
echo "Adding remote..."
git remote remove origin 2>/dev/null || true
git remote add origin "$REPO_URL"

# Ensure main branch
echo "Renaming to main branch..."
git branch -M main

# Push
echo "Pushing to GitHub..."
git push -u origin main

echo ""
echo "════════════════════════════════════════════════════════════════════════════════"
echo "✅ Push complete!"
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""
echo "Next steps:"
echo "  1. Go to: $REPO_URL"
echo "  2. Add license: GPL v3"
echo "  3. Enable: Discussions, Issues, Projects"
echo "  4. Add topics: keyboard, mechanical-keyboard, open-source, hardware"
echo "  5. Create first release: v0.1 (design complete)"
echo ""
