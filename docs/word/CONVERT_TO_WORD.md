# Converting Documentation to Word Document

## Overview

This guide explains how to convert all markdown documentation files into a single Word document (.docx).

---

## Method 1: Using Pandoc (Recommended)

### Prerequisites

Install pandoc:
```bash
# macOS
brew install pandoc

# Ubuntu/Debian
sudo apt-get install pandoc

# Windows
# Download from https://pandoc.org/installing.html
```

### Quick Conversion

```bash
# Run the conversion script
./scripts/convert_docs_to_word.sh
```

This will create: `docs/word/Redis_SRE_Agent_Documentation.docx`

### Manual Conversion

If you want to convert manually:

```bash
# Create combined markdown (optional)
cat docs/flows/AGENT_FLOW_DIAGRAMS.md \
    docs/architecture/MODULAR_ARCHITECTURE.md \
    docs/architecture/KNOWLEDGE_BASE_VECTORIZATION.md \
    docs/architecture/PROBLEM_RESOLUTION.md > combined.md

# Convert to Word
pandoc combined.md -o Redis_SRE_Agent_Documentation.docx \
    --toc \
    --toc-depth=3 \
    --standalone \
    --metadata title="Redis SRE Agent - Complete Documentation"
```

---

## Method 2: Using Python (Alternative)

### Prerequisites

Install Python packages:
```bash
pip install python-docx markdown
```

### Run Conversion

```bash
# Run the Python script
python3 scripts/convert_docs_to_word.py
```

This will create: `docs/word/Redis_SRE_Agent_Documentation.docx`

---

## Method 3: Using Online Converters

### Option A: Pandoc Try (Online)
1. Go to https://pandoc.org/try/
2. Upload markdown files
3. Select output format: DOCX
4. Download converted file

### Option B: CloudConvert
1. Go to https://cloudconvert.com/md-to-docx
2. Upload markdown files
3. Convert and download

---

## Method 4: Using VS Code Extension

1. Install "Markdown PDF" extension in VS Code
2. Open markdown file
3. Right-click → "Markdown PDF: Export (docx)"
4. Repeat for each file
5. Combine in Word

---

## Output

The conversion will create:
- **File:** `docs/word/Redis_SRE_Agent_Documentation.docx`
- **Contents:** All documentation combined into a single Word document
- **Format:** Properly formatted with headings, code blocks, tables, etc.

---

## Troubleshooting

### Pandoc Not Found
```bash
# Install pandoc
brew install pandoc  # macOS
sudo apt-get install pandoc  # Linux
```

### Python Packages Missing
```bash
pip install python-docx markdown
```

### Permission Denied
```bash
chmod +x scripts/convert_docs_to_word.sh
chmod +x scripts/convert_docs_to_word.py
```

---

## Recommended Method

**Use Method 1 (Pandoc)** - It provides the best formatting and preserves:
- Code blocks
- Tables
- Headings hierarchy
- Links
- Images (if any)

---

**Last Updated:** 2025-12-18






