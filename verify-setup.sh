#!/bin/bash

# VA Form Generation MCP Server - Setup Verification

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   VA Form Generation MCP - Setup Verification        ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════╝${NC}"
echo

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
USERNAME=$(whoami)

# Check 1: Dependencies installed
echo -e "${BLUE}[1/5] Checking npm dependencies...${NC}"
if [ -d "$SCRIPT_DIR/node_modules/@modelcontextprotocol" ]; then
    echo -e "${GREEN}✓ Dependencies installed${NC}"
else
    echo -e "${RED}✗ Dependencies missing. Run: npm install${NC}"
    exit 1
fi
echo

# Check 2: Claude Desktop config
echo -e "${BLUE}[2/5] Checking Claude Desktop configuration...${NC}"
CLAUDE_CONFIG="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
if [ -f "$CLAUDE_CONFIG" ]; then
    if grep -q "va-form-generation" "$CLAUDE_CONFIG"; then
        echo -e "${GREEN}✓ Claude Desktop configured${NC}"
    else
        echo -e "${YELLOW}⚠ Claude Desktop config found but va-form-generation not configured${NC}"
        echo -e "${YELLOW}  Add the MCP server to: $CLAUDE_CONFIG${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Claude Desktop config not found${NC}"
    echo -e "${YELLOW}  Create: $CLAUDE_CONFIG${NC}"
fi
echo

# Check 3: MCP server executable
echo -e "${BLUE}[3/5] Checking MCP server...${NC}"
if [ -f "$SCRIPT_DIR/index.js" ]; then
    echo -e "${GREEN}✓ MCP server found${NC}"
    echo -e "  Location: $SCRIPT_DIR/index.js"
else
    echo -e "${RED}✗ MCP server not found${NC}"
    exit 1
fi
echo

# Check 4: Templates
echo -e "${BLUE}[4/5] Checking templates...${NC}"
TEMPLATE_COUNT=$(ls -1 "$SCRIPT_DIR/templates"/*.md 2>/dev/null | wc -l | tr -d ' ')
if [ "$TEMPLATE_COUNT" -ge 5 ]; then
    echo -e "${GREEN}✓ Templates found (${TEMPLATE_COUNT} files)${NC}"
    ls -1 "$SCRIPT_DIR/templates"/*.md | while read file; do
        echo -e "  - $(basename "$file")"
    done
else
    echo -e "${RED}✗ Templates missing or incomplete${NC}"
    exit 1
fi
echo

# Check 5: Node version
echo -e "${BLUE}[5/5] Checking Node.js version...${NC}"
NODE_VERSION=$(node --version)
echo -e "${GREEN}✓ Node.js ${NODE_VERSION}${NC}"
echo

# Summary
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Setup verification complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo
echo -e "${GREEN}Next steps:${NC}"
echo -e "1. Restart Claude Desktop (if using)"
echo -e "2. Reload VS Code/Cursor (if using Claude Code)"
echo -e "3. Test with: ${YELLOW}'Show me all tools from va-form-generation MCP server'${NC}"
echo
