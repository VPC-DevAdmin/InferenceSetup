# Quick Fix: Configure Git for rcl2i Account

## Problem
When you push to `git@github.com-c2li:cld2labs/GenAIModels.git`, commits show as user `xkd9` instead of `rcl2i`.

## Solution (2 Minutes)

### Step 1: Set Git User for This Repository

```bash
cd /Users/raghavdarisi/projects/IntelDell/GenAIModels

# Set your rcl2i username and email
git config user.name "rcl2i"
git config user.email "YOUR_RCL2I_EMAIL@example.com"
```

**Replace** `YOUR_RCL2I_EMAIL@example.com` with your actual rcl2i email address.

### Step 2: Verify Configuration

```bash
# Check it was set correctly
git config user.name
# Should show: rcl2i

git config user.email
# Should show: your rcl2i email
```

### Step 3: Test with a Commit

```bash
# Check current branch
git branch

# Add and commit
git add .
git commit -m "Test commit with rcl2i user"

# Verify the author is correct
git log -1 --pretty=format:'%an <%ae>'
# Should show: rcl2i <your_rcl2i_email>

# Push
git push origin main  # or 'master' depending on your branch
```

## Alternative: Use the Setup Script

```bash
cd /Users/raghavdarisi/projects/IntelDell/GenAIModels
./setup-git-rcl2i.sh
```

This script will prompt you for your rcl2i email and configure everything automatically.

## Current Configuration

| Setting | Current Value | Should Be |
|---------|---------------|-----------|
| Username | `xkd9` | `rcl2i` |
| Email | `iamkarthikdarisi@gmail.com` | Your rcl2i email |
| SSH Host | `github.com-c2li` | ✓ Correct |
| SSH User | `rcl2i` | ✓ Correct |
| SSH Key | `~/.ssh/id_cl2i_work` | ✓ Correct |

## Verify Everything Works

```bash
# 1. Test SSH
ssh -T git@github.com-c2li
# Should say: "Hi rcl2i! You've successfully authenticated..."

# 2. Check git config
git config user.name
git config user.email

# 3. Check remote
git remote -v
# Should show: git@github.com-c2li:cld2labs/GenAIModels.git
```

## If You Already Made Commits with Wrong User

### Fix Last Commit Only
```bash
git commit --amend --reset-author --no-edit
git push --force origin main  # ⚠️ Only if you haven't shared this commit
```

### Fix Multiple Recent Commits
```bash
# Fix last 3 commits
git rebase -i HEAD~3

# For each commit, change 'pick' to 'edit', then:
git commit --amend --reset-author --no-edit
git rebase --continue

# After all commits are fixed:
git push --force origin main  # ⚠️ Use with caution
```

## Quick Reference Card

```bash
# Configure git user (run once per repository)
cd /Users/raghavdarisi/projects/IntelDell/GenAIModels
git config user.name "rcl2i"
git config user.email "rcl2i@example.com"

# Before every commit, verify:
git config user.name  # Should be: rcl2i
git config user.email # Should be: your rcl2i email

# Normal workflow:
git add .
git commit -m "Your message"
git push origin main
```

## Done! ✅

After running the commands above, all future commits will be attributed to your rcl2i account.


