#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  sync-ds.sh — Sincroniza o Design System para o projeto LPs
#
#  Uso:
#    ./sync-ds.sh                           (usa caminho padrão)
#    ./sync-ds.sh /caminho/para/design-system
#
#  O script copia colors_and_type.css, fonts/ e assets/ do DS
#  para landing-pages/.design-system/
# ═══════════════════════════════════════════════════════════════

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Caminho do DS — argumento ou padrão
DS_PATH="${1:-../design-system}"
TARGET=".design-system"

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Sync Design System → Landing Pages          ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""

# Verificar se o DS existe
if [ ! -d "$DS_PATH" ]; then
  echo -e "${RED}✗ Design System não encontrado em: $DS_PATH${NC}"
  echo "  Uso: ./sync-ds.sh /caminho/para/design-system"
  exit 1
fi

# Verificar arquivos essenciais
if [ ! -f "$DS_PATH/colors_and_type.css" ]; then
  echo -e "${RED}✗ Arquivo colors_and_type.css não encontrado no DS${NC}"
  exit 1
fi

echo -e "${GREEN}✓${NC} Design System encontrado: $DS_PATH"

# Criar pasta destino
mkdir -p "$TARGET"

# Sync colors_and_type.css
echo -e "${YELLOW}→${NC} Sincronizando colors_and_type.css..."
cp "$DS_PATH/colors_and_type.css" "$TARGET/colors_and_type.css"

# Sync fonts/
if [ -d "$DS_PATH/fonts" ]; then
  echo -e "${YELLOW}→${NC} Sincronizando fonts/..."
  rm -rf "$TARGET/fonts"
  cp -r "$DS_PATH/fonts" "$TARGET/fonts"
else
  echo -e "${YELLOW}⚠${NC} Pasta fonts/ não encontrada no DS — pulando"
fi

# Sync assets/
if [ -d "$DS_PATH/assets" ]; then
  echo -e "${YELLOW}→${NC} Sincronizando assets/..."
  rm -rf "$TARGET/assets"
  cp -r "$DS_PATH/assets" "$TARGET/assets"
else
  echo -e "${YELLOW}⚠${NC} Pasta assets/ não encontrada no DS — pulando"
fi

# Registrar data do sync
echo "$(date -u '+%Y-%m-%dT%H:%M:%SZ') — synced from $DS_PATH" >> "$TARGET/.sync-log"

echo ""
echo -e "${GREEN}✓ Sync concluído!${NC}"
echo -e "  Origem:  ${YELLOW}$DS_PATH${NC}"
echo -e "  Destino: ${YELLOW}$TARGET/${NC}"
echo ""
echo -e "  Arquivos sincronizados:"
echo -e "    • colors_and_type.css"
[ -d "$TARGET/fonts" ]  && echo -e "    • fonts/ ($(ls "$TARGET/fonts" | wc -l | tr -d ' ') arquivos)"
[ -d "$TARGET/assets" ] && echo -e "    • assets/ ($(ls "$TARGET/assets" | wc -l | tr -d ' ') arquivos)"
echo ""
