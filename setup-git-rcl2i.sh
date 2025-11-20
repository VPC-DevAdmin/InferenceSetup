#!/bin/bash
# Configure git to use rcl2i account for this repository

cd "$(dirname "$0")"

echo "============================================"
echo "Git Configuration for rcl2i Account"
echo "============================================"
echo ""

# Prompt for rcl2i credentials
read -p "Enter rcl2i GitHub username [default: rcl2i]: " RCL2I_USERNAME
RCL2I_USERNAME=${RCL2I_USERNAME:-rcl2i}

read -p "Enter rcl2i email: " RCL2I_EMAIL

if [ -z "$RCL2I_EMAIL" ]; then
    echo "❌ Email is required!"
    exit 1
fi

echo ""
echo "Setting git configuration for this repository..."

# Set git config for this repo only
git config user.name "$RCL2I_USERNAME"
git config user.email "$RCL2I_EMAIL"

echo ""
echo "✓ Configuration complete!"
echo ""
echo "Current git settings:"
echo "  Name:  $(git config user.name)"
echo "  Email: $(git config user.email)"
echo ""

# Test SSH connection
echo "Testing SSH connection to GitHub..."
if ssh -T git@github.com-c2li 2>&1 | grep -q "successfully authenticated"; then
    echo "✓ SSH authentication successful!"
else
    echo "⚠️  SSH authentication test:"
    ssh -T git@github.com-c2li 2>&1
fi

echo ""
echo "Remote repository:"
git remote -v

echo ""
echo "============================================"
echo "You're all set! Future commits will use:"
echo "  $RCL2I_USERNAME <$RCL2I_EMAIL>"
echo "============================================"
echo ""
echo "To verify before committing:"
echo "  git config user.name"
echo "  git config user.email"
echo ""


