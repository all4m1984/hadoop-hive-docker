# Git Setup Guide

Quick guide to prepare and push this repository to Git.

---

## 📋 Pre-Commit Checklist

✅ All items checked:

- [x] Temporary fix scripts removed
- [x] Old/duplicate files deleted
- [x] `.gitignore` files created
- [x] Runtime data excluded
- [x] Documentation cleaned up
- [x] Scripts tested and working
- [x] Configuration files present

**Status:** Ready for git! 🎉

---

## 🚀 Git Commands

### Option 1: New Repository

```bash
# Navigate to project root
cd "/Users/aalamsyah/Downloads/Customer/Home Credit PH"

# Initialize git
git init

# Add all files (respects .gitignore)
git add .

# Check what will be committed
git status

# Make first commit
git commit -m "Initial commit: Hadoop + Hive containerized infrastructure

- Complete Docker-based Hadoop and Hive setup
- Uses bde2020 images with local execution mode
- Includes automated setup scripts
- Sample CRM data with 100 records
- Comprehensive documentation"

# Add remote repository (replace with your URL)
git remote add origin https://github.com/yourusername/your-repo-name.git

# Push to remote
git push -u origin main
```

---

### Option 2: Add to Existing Repository

```bash
# Navigate to your existing repo
cd /path/to/your/repo

# Copy hadoop-docker folder
cp -r "/Users/aalamsyah/Downloads/Customer/Home Credit PH/hadoop-docker" .

# Add to git
git add hadoop-docker/

# Commit
git commit -m "Add Hadoop + Hive containerized setup"

# Push
git push
```

---

## 📊 What Gets Committed

### ✅ Included in Git

**Scripts:**
- All `.sh` files (executable setup scripts)
- All `.hql` files (SQL scripts)

**Configuration:**
- `docker-compose.yml`
- `hadoop.env`
- `.hiverc`
- `.gitignore`

**Documentation:**
- All `.md` files
- Sample CSV data

**Structure:**
- `data_load/` folder with sample data

---

### ❌ Excluded from Git

**Runtime Data:**
- `data/` - PostgreSQL database files
- `hdfs/` - HDFS data files
- `*.log` - Log files

**OS/IDE:**
- `.DS_Store`
- `.vscode/`
- `.idea/`

**Temporary:**
- `*.tmp`
- `*.bak`

These are automatically ignored by `.gitignore`

---

## 🔍 Verify Before Pushing

```bash
# Check status
git status

# See what will be committed
git diff --cached

# Count files
git ls-files | wc -l

# Should see ~19 files in hadoop-docker/
```

---

## 📝 Recommended .gitattributes

For better line ending handling, create `.gitattributes`:

```bash
cat > .gitattributes << 'EOF'
# Shell scripts
*.sh text eol=lf

# SQL files
*.hql text eol=lf
*.sql text eol=lf

# Configuration
*.yml text eol=lf
*.env text eol=lf

# Documentation
*.md text eol=lf

# CSV data
*.csv text eol=lf
EOF
```

Then:
```bash
git add .gitattributes
git commit -m "Add .gitattributes for consistent line endings"
```

---

## 🏷️ Suggested Tags

After first commit:

```bash
# Tag the initial release
git tag -a v1.0.0 -m "Initial release: Hadoop + Hive containerized setup

Features:
- One-click setup script
- Automated data loading
- Local execution mode for queries
- Complete documentation
- Sample CRM dataset"

# Push tags
git push --tags
```

---

## 📦 Repository Description

For GitHub/GitLab repository description:

```
Complete Docker-based Hadoop and Hive infrastructure for CRM data processing. 
One-click setup with bde2020 images, local execution mode, and comprehensive 
documentation. Perfect for development, demos, and small to medium datasets.
```

**Topics/Tags:**
- hadoop
- hive
- docker
- big-data
- data-engineering
- containerization
- bde2020
- analytics
- sql

---

## 📖 README.md Preview

Your repository will show:

**Main Features:**
- 🚀 One-command setup
- 🐳 Docker-based (5 containers)
- 📊 Sample CRM data (100 records)
- 📚 Complete documentation
- ⚙️ Production-ready configuration
- 🔧 Interactive management menu

---

## 🔗 Create Remote Repository

### GitHub
1. Go to https://github.com/new
2. Name: `hadoop-hive-docker` (or your choice)
3. Description: Use the one above
4. Make it **Public** or **Private**
5. **Don't** initialize with README (we have one)
6. Click "Create repository"
7. Copy the remote URL
8. Use in: `git remote add origin <URL>`

### GitLab
1. Go to https://gitlab.com/projects/new
2. Name: `hadoop-hive-docker`
3. Visibility: Public/Private
4. **Don't** initialize with README
5. Click "Create project"
6. Copy the remote URL
7. Use in: `git remote add origin <URL>`

---

## 🎯 Post-Push Tasks

After pushing to remote:

1. **Add a nice README badge** (optional):
   ```markdown
   ![Docker](https://img.shields.io/badge/Docker-Ready-blue)
   ![Hadoop](https://img.shields.io/badge/Hadoop-3.2.1-orange)
   ![Hive](https://img.shields.io/badge/Hive-2.3.2-yellow)
   ```

2. **Set up GitHub Pages** (optional):
   - For documentation hosting
   - Settings → Pages → Deploy from branch

3. **Add topics** to your repo:
   - Click gear icon next to "About"
   - Add relevant topics

4. **Enable Issues/Discussions**:
   - For user questions and support

---

## ✅ Final Verification

After pushing, verify:

```bash
# Check remote
git remote -v

# Check branch
git branch

# Check commit history
git log --oneline

# Check clean working directory
git status
```

Should show:
```
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
```

---

## 🎉 You're Done!

Your Hadoop + Hive setup is now:
- ✅ Clean and organized
- ✅ Git-ready
- ✅ Well documented
- ✅ Production-ready
- ✅ Shareable

Share the repository URL with your team! 🚀

---

**Need Help?**
- See `README.md` for usage
- See `START_HERE.md` for quick start
- See `REPOSITORY_STRUCTURE.md` for structure

