#!/bin/bash
# Convert all markdown documentation to a single Word document

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}📄 Converting Redis SRE Agent Documentation to Word Document${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Check if pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo -e "${YELLOW}❌ Error: pandoc is not installed${NC}"
    echo "Please install pandoc: brew install pandoc"
    exit 1
fi

# Set paths
DOCS_DIR="docs"
OUTPUT_DIR="docs/word"
OUTPUT_FILE="${OUTPUT_DIR}/Redis_SRE_Agent_Complete_Documentation.docx"
TEMP_MD="${OUTPUT_DIR}/combined_documentation.md"

# Create output directory
mkdir -p "${OUTPUT_DIR}"

echo -e "${YELLOW}📋 Collecting documentation files...${NC}"

# Create combined markdown file with title page
cat > "${TEMP_MD}" << 'EOF'
---
title: "Redis SRE Agent - Complete Documentation"
author: "Redis SRE Agent Team"
date: "2025-12-18"
---

# Redis SRE Agent
## Complete Documentation

**Version:** 0.1.0  
**Generated:** $(date +"%Y-%m-%d %H:%M:%S")  
**Total Documentation:** 5,500+ lines

---

**Table of Contents**

This document contains comprehensive documentation for the Redis SRE Agent, including:

1. **Documentation Index** - Overview and quick reference
2. **Agent Flow Diagrams** - End-to-end flow diagrams for 3 scenarios
3. **Modular Architecture** - Reusability guide and component architecture
4. **Knowledge Base Vectorization** - Complete vectorization process
5. **Problem Resolution** - Scripts, commands, and resolution steps

---

EOF

# Add date to the file
sed -i '' "s/\$(date +\"%Y-%m-%d %H:%M:%S\")/$(date +"%Y-%m-%d %H:%M:%S")/g" "${TEMP_MD}"

# Function to add file with header
add_file() {
    local file="$1"
    local title="$2"
    
    if [ -f "$file" ]; then
        echo "" >> "${TEMP_MD}"
        echo "---" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        echo "# $title" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        echo "**Source File:** \`$file\`" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        cat "$file" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        echo -e "${GREEN}  ✅ Added: $title${NC}"
    else
        echo -e "${YELLOW}  ⚠️  Warning: File not found: $file${NC}"
    fi
}

# Add documentation files in the specified order
echo ""
echo -e "${YELLOW}📝 Combining documentation files...${NC}"
echo ""

# 1. Documentation Index
add_file "${DOCS_DIR}/DOCUMENTATION_INDEX.md" "Documentation Index"

# 2. Flow Diagrams
add_file "${DOCS_DIR}/flows/AGENT_FLOW_DIAGRAMS.md" "Agent Flow Diagrams"

# 3. Modular Architecture
add_file "${DOCS_DIR}/architecture/MODULAR_ARCHITECTURE.md" "Modular Architecture & Reusability Guide"

# 4. Knowledge Base Vectorization
add_file "${DOCS_DIR}/architecture/KNOWLEDGE_BASE_VECTORIZATION.md" "Knowledge Base Vectorization"

# 5. Problem Resolution
add_file "${DOCS_DIR}/architecture/PROBLEM_RESOLUTION.md" "Problem Resolution - Scripts and Commands"

echo ""
echo -e "${GREEN}✅ Combined markdown file created: ${TEMP_MD}${NC}"
echo ""

# Convert to Word document with enhanced formatting
echo -e "${YELLOW}🔄 Converting to Word document (this may take a moment)...${NC}"
echo ""

pandoc "${TEMP_MD}" \
    -o "${OUTPUT_FILE}" \
    --from markdown+smart \
    --to docx \
    --toc \
    --toc-depth=3 \
    --standalone \
    --reference-doc="${OUTPUT_DIR}/reference.docx" 2>/dev/null || \
pandoc "${TEMP_MD}" \
    -o "${OUTPUT_FILE}" \
    --from markdown+smart \
    --to docx \
    --toc \
    --toc-depth=3 \
    --standalone \
    --metadata title="Redis SRE Agent - Complete Documentation" \
    --metadata author="Redis SRE Agent Team" \
    --metadata date="$(date +'%Y-%m-%d')" \
    --highlight-style=tango \
    --wrap=preserve

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ Successfully created Word document!${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${GREEN}📄 Output file: ${OUTPUT_FILE}${NC}"
    echo ""
    
    # Get file size
    if [ -f "${OUTPUT_FILE}" ]; then
        FILE_SIZE=$(du -h "${OUTPUT_FILE}" | cut -f1)
        echo -e "${GREEN}📊 File size: ${FILE_SIZE}${NC}"
    fi
    
    echo ""
    echo -e "${YELLOW}📋 Document includes:${NC}"
    echo "   • Documentation Index"
    echo "   • Agent Flow Diagrams (3 scenarios)"
    echo "   • Modular Architecture & Reusability"
    echo "   • Knowledge Base Vectorization"
    echo "   • Problem Resolution Guide"
    echo ""
    
    # Clean up temporary file
    rm -f "${TEMP_MD}"
    echo -e "${GREEN}✅ Cleaned up temporary files${NC}"
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}🎉 Conversion complete!${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${YELLOW}💡 Tip: Open the Word document and update the Table of Contents${NC}"
    echo -e "${YELLOW}   (Right-click TOC → Update Field)${NC}"
else
    echo ""
    echo -e "${YELLOW}❌ Error: Failed to convert to Word document${NC}"
    exit 1
fi






