# How to Convert Documentation to Word Document

## Quick Start

### Option 1: Using Pandoc (Best Quality) ⭐

**Step 1: Install Pandoc**
```bash
# macOS
brew install pandoc

# Ubuntu/Debian
sudo apt-get install pandoc

# Windows
# Download installer from: https://pandoc.org/installing.html
```

**Step 2: Run Conversion Script**
```bash
./scripts/convert_docs_to_word.sh
```

**Output:** `docs/word/Redis_SRE_Agent_Documentation.docx`

---

### Option 2: Using Python

**Step 1: Install Python Packages**
```bash
pip install python-docx markdown
```

**Step 2: Run Conversion Script**
```bash
python3 scripts/convert_docs_to_word.py
```

**Output:** `docs/word/Redis_SRE_Agent_Documentation.docx`

---

### Option 3: Manual Pandoc Command

```bash
# Create output directory
mkdir -p docs/word

# Convert all documentation files
pandoc \
    docs/DOCUMENTATION_INDEX.md \
    docs/flows/AGENT_FLOW_DIAGRAMS.md \
    docs/architecture/MODULAR_ARCHITECTURE.md \
    docs/architecture/KNOWLEDGE_BASE_VECTORIZATION.md \
    docs/architecture/PROBLEM_RESOLUTION.md \
    -o docs/word/Redis_SRE_Agent_Documentation.docx \
    --toc \
    --toc-depth=3 \
    --standalone \
    --metadata title="Redis SRE Agent - Complete Documentation" \
    --metadata author="Redis SRE Agent Team"
```

---

## What Gets Converted

The following documentation files will be included:

1. ✅ Documentation Index
2. ✅ Agent Flow Diagrams (3 scenarios)
3. ✅ Modular Architecture & Reusability Guide
4. ✅ Knowledge Base Vectorization Guide
5. ✅ Problem Resolution Guide

**Total:** ~5,500+ lines of documentation

---

## Output File

- **Location:** `docs/word/Redis_SRE_Agent_Documentation.docx`
- **Format:** Microsoft Word (.docx)
- **Features:**
  - Table of Contents (auto-generated)
  - Proper heading hierarchy
  - Code blocks with syntax highlighting
  - Tables and lists
  - All formatting preserved

---

## Troubleshooting

### "pandoc: command not found"
```bash
# Install pandoc first
brew install pandoc  # macOS
```

### "Permission denied"
```bash
chmod +x scripts/convert_docs_to_word.sh
```

### Python packages missing
```bash
pip install python-docx markdown
```

---

## Alternative: Online Conversion

If you can't install tools locally:

1. **Pandoc Try (Online):**
   - Go to: https://pandoc.org/try/
   - Upload markdown files
   - Select DOCX output
   - Download

2. **CloudConvert:**
   - Go to: https://cloudconvert.com/md-to-docx
   - Upload files
   - Convert and download

---

## Recommended Method

**⭐ Use Pandoc (Option 1)** - Provides the best formatting and preserves all markdown features.

---

**Ready to convert?** Run: `./scripts/convert_docs_to_word.sh`






