#!/bin/bash
# Load Redis Knowledge Base into the SRE Agent
# This script checks if knowledge base is loaded and loads it if needed

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo "═══════════════════════════════════════════════════════════════"
echo -e "${GREEN}📚 Redis SRE Agent - Knowledge Base Loader${NC}"
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Check if Docker containers are running
log "Checking Docker containers..."
if ! docker-compose ps sre-agent | grep -q "Up"; then
    error "sre-agent container is not running"
    echo "Please start it with: docker-compose up -d sre-agent sre-worker"
    exit 1
fi

if ! docker-compose ps sre-worker | grep -q "Up"; then
    warning "sre-worker container is not running"
    echo "Starting sre-worker..."
    docker-compose up -d sre-worker
    sleep 5
fi

success "Docker containers are running"
echo ""

# Check current knowledge base status
log "Checking current knowledge base status..."

KB_STATS=$(docker-compose exec -T sre-agent redis-sre-agent knowledge search "test" --limit 1 2>&1 || echo "error")

if echo "$KB_STATS" | grep -q "No results found\|Found.*results"; then
    log "Knowledge base appears to be accessible"
    
    # Try to get stats via API if possible
    API_STATS=$(curl -s http://localhost:8000/api/v1/knowledge/stats 2>/dev/null || echo "{}")
    if echo "$API_STATS" | grep -q "total_documents"; then
        TOTAL_DOCS=$(echo "$API_STATS" | python3 -c "import sys, json; print(json.load(sys.stdin).get('total_documents', 0))" 2>/dev/null || echo "0")
        if [ "$TOTAL_DOCS" -gt 0 ]; then
            success "Knowledge base is already loaded with $TOTAL_DOCS documents"
            echo ""
            echo "💡 To reload or update the knowledge base, run:"
            echo "   ./scripts/load_knowledge_base.sh --force"
            exit 0
        fi
    fi
else
    warning "Knowledge base may not be loaded or accessible"
fi

echo ""

# Ask for confirmation unless --force flag is used
if [ "$1" != "--force" ]; then
    log "Knowledge base needs to be loaded"
    echo ""
    echo "This will:"
    echo "  1. Scrape Redis documentation from redis.io"
    echo "  2. Scrape Redis Knowledge Base articles"
    echo "  3. Generate sample runbooks"
    echo "  4. Ingest all documents into the vector knowledge base"
    echo ""
    echo "This process may take 10-30 minutes depending on network speed."
    echo ""
    read -p "Continue? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted."
        exit 0
    fi
fi

echo ""
log "Starting knowledge base loading process..."
echo ""

# Step 1: Run scraping pipeline
log "Step 1/3: Scraping Redis documentation..."
echo ""

docker-compose exec -T sre-agent redis-sre-agent pipeline scrape \
    --scrapers redis_docs,redis_kb,redis_runbooks 2>&1 | tee /tmp/kb_scrape.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    error "Scraping failed. Check logs above."
    exit 1
fi

success "Scraping completed"
echo ""

# Step 2: Run ingestion pipeline
log "Step 2/3: Ingesting documents into knowledge base..."
echo ""

docker-compose exec -T sre-agent redis-sre-agent pipeline ingest 2>&1 | tee /tmp/kb_ingest.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    error "Ingestion failed. Check logs above."
    exit 1
fi

success "Ingestion completed"
echo ""

# Step 3: Verify knowledge base
log "Step 3/3: Verifying knowledge base..."
echo ""

sleep 3  # Give it a moment to index

# Test search
TEST_QUERY="memory optimization"
log "Testing search with query: '$TEST_QUERY'"

SEARCH_RESULT=$(docker-compose exec -T sre-agent redis-sre-agent knowledge search "$TEST_QUERY" --limit 3 2>&1 || echo "error")

if echo "$SEARCH_RESULT" | grep -q "Found.*results\|Result"; then
    success "Knowledge base search is working!"
    echo ""
    echo "Sample results:"
    echo "$SEARCH_RESULT" | head -20
else
    warning "Knowledge base search test returned unexpected results"
    echo "Result: $SEARCH_RESULT"
fi

echo ""

# Get final stats
log "Getting knowledge base statistics..."

API_STATS=$(curl -s http://localhost:8000/api/v1/knowledge/stats 2>/dev/null || echo "{}")

if echo "$API_STATS" | grep -q "total_documents"; then
    TOTAL_DOCS=$(echo "$API_STATS" | python3 -c "import sys, json; print(json.load(sys.stdin).get('total_documents', 0))" 2>/dev/null || echo "0")
    TOTAL_CHUNKS=$(echo "$API_STATS" | python3 -c "import sys, json; print(json.load(sys.stdin).get('total_chunks', 0))" 2>/dev/null || echo "0")
    STORAGE_MB=$(echo "$API_STATS" | python3 -c "import sys, json; print(json.load(sys.stdin).get('storage_size_mb', 0))" 2>/dev/null || echo "0")
    
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    success "Knowledge Base Loaded Successfully!"
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    echo "📊 Statistics:"
    echo "   • Total Documents: $TOTAL_DOCS"
    echo "   • Total Chunks: $TOTAL_CHUNKS"
    echo "   • Storage Size: ${STORAGE_MB} MB"
    echo ""
    echo "🔍 Test the knowledge base:"
    echo "   docker-compose exec sre-agent redis-sre-agent knowledge search 'your query'"
    echo ""
    echo "   Or via API:"
    echo "   curl 'http://localhost:8000/api/v1/knowledge/search?query=memory+usage&limit=5'"
    echo ""
else
    warning "Could not retrieve statistics from API"
    echo "Knowledge base may still be loading. Please check manually."
fi

echo ""
success "Knowledge base loading process completed!"
echo ""

