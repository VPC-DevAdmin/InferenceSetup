# Git Setup Guide for Multiple GitHub Accounts

## Current Situation

You have:
- **Repository**: `git@github.com-c2li:cld2labs/GenAIModels.git`
- **Current User**: `xkd9` (iamkarthikdarisi@gmail.com)
- **Desired**: Use c2li account credentials

## Fix: Configure Git User for This Repository

### Option 1: Set User for This Repository Only (Recommended)

```bash
cd /Users/raghavdarisi/projects/IntelDell/GenAIModels

# Set the correct username and email for c2li account
git config user.name "YOUR_C2LI_USERNAME"
git config user.email "YOUR_C2LI_EMAIL@example.com"

# Verify the configuration
git config user.name
git config user.email
```

Replace:
- `YOUR_C2LI_USERNAME` with your c2li GitHub username
- `YOUR_C2LI_EMAIL@example.com` with your c2li email

### Option 2: Check Current Configuration

```bash
# Check local (repository-specific) config
git config --local user.name
git config --local user.email

# Check global config
git config --global user.name
git config --global user.email

# See all git config
git config --list --show-origin
```

## SSH Configuration

Your SSH config should look like this:

```bash
# File: ~/.ssh/config

# c2li GitHub Account
Host github.com-c2li
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_rsa_c2li
    IdentitiesOnly yes

# Personal GitHub Account (if you have one)
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_rsa
    IdentitiesOnly yes
```

### Verify SSH Configuration

```bash
# Check SSH config
cat ~/.ssh/config

# Test SSH connection
ssh -T git@github.com-c2li
# Should output: Hi c2li! You've successfully authenticated...

# List SSH keys
ls -la ~/.ssh/
```

## Complete Setup Steps

### Step 1: Configure Git User for This Repo

```bash
cd /Users/raghavdarisi/projects/IntelDell/GenAIModels

# Example: If c2li username is "c2li" and email is "c2li@example.com"
git config user.name "c2li"
git config user.email "c2li@example.com"
```

### Step 2: Verify Configuration

```bash
# Check what's configured
git config user.name
git config user.email

# Verify remote
git remote -v
```

### Step 3: Test Push

```bash
# Check current branch
git branch

# Make a test commit (if needed)
git add .
git commit -m "Test commit with correct user"

# Push
git push origin main
# or
git push origin master
```

### Step 4: Verify Author in GitHub

After pushing, check on GitHub that the commit shows the correct author (c2li account).

## Managing Multiple Git Identities

### Method 1: Per-Repository Configuration (Current Method)

```bash
# Navigate to each repository and set user
cd /path/to/work/repo
git config user.name "work_username"
git config user.email "work@email.com"

cd /path/to/personal/repo
git config user.name "personal_username"
git config user.email "personal@email.com"
```

### Method 2: Conditional Git Configuration (Advanced)

Edit `~/.gitconfig`:

```ini
[user]
    name = xkd9
    email = iamkarthikdarisi@gmail.com

# Conditional config for work projects
[includeIf "gitdir:~/projects/IntelDell/"]
    path = ~/.gitconfig-c2li

[includeIf "gitdir:~/work/"]
    path = ~/.gitconfig-c2li
```

Create `~/.gitconfig-c2li`:

```ini
[user]
    name = c2li
    email = c2li@example.com
```

### Method 3: Using Git Aliases

Add to `~/.gitconfig`:

```ini
[alias]
    use-c2li = "!git config user.name 'c2li' && git config user.email 'c2li@example.com'"
    use-personal = "!git config user.name 'xkd9' && git config user.email 'iamkarthikdarisi@gmail.com'"
    whoami = "!echo \"$(git config user.name) <$(git config user.email)>\""
```

Usage:
```bash
cd /path/to/repo
git use-c2li
git whoami  # Verify
```

## Quick Reference Commands

### Check Current User
```bash
git config user.name
git config user.email
```

### Change User (Local Repo)
```bash
git config user.name "NEW_NAME"
git config user.email "NEW_EMAIL"
```

### Change User (Global)
```bash
git config --global user.name "NEW_NAME"
git config --global user.email "NEW_EMAIL"
```

### Remove User Config
```bash
git config --unset user.name
git config --unset user.email
```

### View All Config
```bash
git config --list --show-origin
```

### Check Last Commit Author
```bash
git log -1 --pretty=format:'%an <%ae>'
```

### Amend Last Commit Author
```bash
# If you committed with wrong user
git commit --amend --author="Correct Name <correct@email.com>"
```

## Troubleshooting

### Issue: Wrong User Shows Up in Commits

**Solution:**
```bash
# Check current config
git config user.name
git config user.email

# Set correct user
git config user.name "correct_username"
git config user.email "correct@email.com"

# If already committed, amend the last commit
git commit --amend --reset-author --no-edit
```

### Issue: SSH Permission Denied

**Solution:**
```bash
# Test SSH connection
ssh -T git@github.com-c2li

# If fails, check SSH key
ssh-add -l

# Add SSH key if needed
ssh-add ~/.ssh/id_rsa_c2li

# Verify SSH config
cat ~/.ssh/config
```

### Issue: Can't Push to Repository

**Solution:**
```bash
# Check remote URL
git remote -v

# If wrong, update it
git remote set-url origin git@github.com-c2li:cld2labs/GenAIModels.git

# Check branch
git branch

# Push with explicit remote and branch
git push origin main
```

### Issue: Need to Change Author of Multiple Commits

**Solution:**
```bash
# Rebase and change author (last 3 commits)
git rebase -i HEAD~3

# For each commit, mark as 'edit', then:
git commit --amend --author="New Author <new@email.com>" --no-edit
git rebase --continue
```

## Verification Checklist

Before committing:
- [ ] `git config user.name` shows correct name
- [ ] `git config user.email` shows correct email
- [ ] `git remote -v` shows correct repository URL
- [ ] `ssh -T git@github.com-c2li` authenticates successfully

After committing:
- [ ] `git log -1` shows correct author
- [ ] GitHub shows correct user after push

## Quick Setup Script

Save this as `setup-git-c2li.sh`:

```bash
#!/bin/bash
# Quick setup script for c2li git configuration

cd /Users/raghavdarisi/projects/IntelDell/GenAIModels

echo "Setting up git for c2li account..."
echo ""

read -p "Enter c2li username: " C2LI_USERNAME
read -p "Enter c2li email: " C2LI_EMAIL

git config user.name "$C2LI_USERNAME"
git config user.email "$C2LI_EMAIL"

echo ""
echo "Configuration set:"
echo "  Name:  $(git config user.name)"
echo "  Email: $(git config user.email)"
echo ""

# Verify SSH
echo "Testing SSH connection..."
ssh -T git@github.com-c2li 2>&1 | grep -i "successfully authenticated" && echo "✓ SSH works!" || echo "⚠️  SSH test failed"

echo ""
echo "Setup complete!"
```

## Common Workflows

### Daily Workflow

```bash
# 1. Check which user you are
git config user.name

# 2. Make changes
# ... edit files ...

# 3. Stage and commit
git add .
git commit -m "Your commit message"

# 4. Push
git push origin main

# 5. Verify on GitHub web interface
```

### Switching Between Accounts

```bash
# When working on c2li projects
cd ~/projects/IntelDell/GenAIModels
git config user.name "c2li"
git config user.email "c2li@example.com"

# When working on personal projects
cd ~/personal/project
git config user.name "xkd9"
git config user.email "iamkarthikdarisi@gmail.com"
```

## Resources

- [Git Configuration Documentation](https://git-scm.com/docs/git-config)
- [Managing Multiple SSH Keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)
- [GitHub Multiple Accounts](https://gist.github.com/rahularity/86da20fe3858e6b311de068201d279e3)

---

**Quick Commands Summary:**

```bash
# Set user for current repo
git config user.name "c2li"
git config user.email "c2li@example.com"

# Verify
git config user.name && git config user.email

# Test SSH
ssh -T git@github.com-c2li

# Push
git push origin main
```


