#!/bin/bash
# Convert all markdown documentation to a single Word document

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}📄 Converting Markdown Documentation to Word Document${NC}"
echo ""

# Check if pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo -e "${RED}❌ Error: pandoc is not installed${NC}"
    echo ""
    echo "Please install pandoc:"
    echo "  macOS:   brew install pandoc"
    echo "  Ubuntu:  sudo apt-get install pandoc"
    echo "  Windows: Download from https://pandoc.org/installing.html"
    exit 1
fi

# Set paths
DOCS_DIR="docs"
OUTPUT_DIR="docs/word"
OUTPUT_FILE="${OUTPUT_DIR}/Redis_SRE_Agent_Documentation.docx"
TEMP_MD="${OUTPUT_DIR}/combined_documentation.md"

# Create output directory
mkdir -p "${OUTPUT_DIR}"

echo -e "${YELLOW}📋 Collecting documentation files...${NC}"

# Create combined markdown file
cat > "${TEMP_MD}" << 'EOF'
# Redis SRE Agent - Complete Documentation

**Generated:** $(date)
**Version:** 0.1.0

---

EOF

# Add date
echo "**Generated:** $(date)" >> "${TEMP_MD}"
echo "" >> "${TEMP_MD}"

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
        echo "**Source:** \`$file\`" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        cat "$file" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
        echo "" >> "${TEMP_MD}"
    else
        echo -e "${YELLOW}⚠️  Warning: File not found: $file${NC}"
    fi
}

# Add documentation files in order
echo -e "${YELLOW}📝 Combining documentation files...${NC}"

# 1. Documentation Index
add_file "${DOCS_DIR}/DOCUMENTATION_INDEX.md" "Documentation Index"

# 2. Flow Diagrams
add_file "${DOCS_DIR}/flows/AGENT_FLOW_DIAGRAMS.md" "Agent Flow Diagrams"

# 3. Modular Architecture
add_file "${DOCS_DIR}/architecture/MODULAR_ARCHITECTURE.md" "Modular Architecture & Reusability"

# 4. Knowledge Base Vectorization
add_file "${DOCS_DIR}/architecture/KNOWLEDGE_BASE_VECTORIZATION.md" "Knowledge Base Vectorization"

# 5. Problem Resolution
add_file "${DOCS_DIR}/architecture/PROBLEM_RESOLUTION.md" "Problem Resolution - Scripts and Commands"

echo -e "${GREEN}✅ Combined markdown file created: ${TEMP_MD}${NC}"
echo ""

# Convert to Word document
echo -e "${YELLOW}🔄 Converting to Word document...${NC}"

pandoc "${TEMP_MD}" \
    -o "${OUTPUT_FILE}" \
    --from markdown \
    --to docx \
    --reference-doc="${OUTPUT_DIR}/reference.docx" 2>/dev/null || \
pandoc "${TEMP_MD}" \
    -o "${OUTPUT_FILE}" \
    --from markdown \
    --to docx \
    --toc \
    --toc-depth=3 \
    --standalone \
    --metadata title="Redis SRE Agent - Complete Documentation" \
    --metadata author="Redis SRE Agent Team" \
    --metadata date="$(date +'%Y-%m-%d')"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Successfully created Word document!${NC}"
    echo ""
    echo -e "${GREEN}📄 Output file: ${OUTPUT_FILE}${NC}"
    echo ""
    echo -e "${YELLOW}File size:$(du -h "${OUTPUT_FILE}" | cut -f1)${NC}"
    
    # Clean up temporary file
    rm -f "${TEMP_MD}"
    echo -e "${GREEN}✅ Cleaned up temporary files${NC}"
else
    echo -e "${RED}❌ Error: Failed to convert to Word document${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}🎉 Conversion complete!${NC}"






