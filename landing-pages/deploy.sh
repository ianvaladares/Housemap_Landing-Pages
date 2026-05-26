#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  Housemap Design System — Deploy to GitHub
#  Extrai o zip do projeto e faz push automático
# ═══════════════════════════════════════════════════════════════

set -e

# ── Configuração ──────────────────────────────────────────────
REPO_URL="git@github.com:ianvaladares/housemap-guide-agent.git"
BRANCH="main"
COMMIT_MSG="feat: atualizar Housemap Design System — imóveis BA"
ZIP_NAME="Housemap Design System.zip"       # nome do zip baixado
TARGET_DIR="./housemap-design-system"       # pasta temporária de trabalho
SUBFOLDER=""                                 # deixe vazio para raiz do repo,
                                             # ou ex: "design-system" para subpasta

# ── Cores ─────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Housemap Design System → GitHub Deploy      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""

# ── 1. Verificar se o zip existe ──────────────────────────────
if [ ! -f "$ZIP_NAME" ]; then
  echo -e "${RED}✗ Arquivo '$ZIP_NAME' não encontrado nesta pasta.${NC}"
  echo "  Coloque o zip baixado do Claude na mesma pasta deste script."
  echo "  Ou altere a variável ZIP_NAME no topo do script."
  exit 1
fi
echo -e "${GREEN}✓${NC} Zip encontrado: $ZIP_NAME"

# ── 2. Verificar git ─────────────────────────────────────────
if ! command -v git &> /dev/null; then
  echo -e "${RED}✗ Git não encontrado. Instale: https://git-scm.com${NC}"
  exit 1
fi
echo -e "${GREEN}✓${NC} Git disponível"

# ── 3. Verificar autenticação SSH ────────────────────────────
if ! ssh -T git@github.com 2>&1 | grep -q "successfully authenticated"; then
  echo -e "${YELLOW}⚠ SSH com GitHub pode não estar configurado.${NC}"
  echo "  Se o push falhar, configure: https://docs.github.com/en/authentication"
  echo "  Ou troque REPO_URL para HTTPS no topo do script."
  echo ""
fi

# ── 4. Clonar o repo ─────────────────────────────────────────
echo ""
echo -e "${YELLOW}→ Clonando $REPO_URL (branch: $BRANCH)...${NC}"

if [ -d "$TARGET_DIR" ]; then
  echo "  Removendo pasta temporária anterior..."
  rm -rf "$TARGET_DIR"
fi

git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$TARGET_DIR" 2>/dev/null || {
  echo -e "${YELLOW}  Branch '$BRANCH' não existe. Criando repo novo...${NC}"
  mkdir -p "$TARGET_DIR"
  cd "$TARGET_DIR"
  git init
  git remote add origin "$REPO_URL"
  git checkout -b "$BRANCH"
  cd ..
}
echo -e "${GREEN}✓${NC} Repo clonado"

# ── 5. Extrair zip ───────────────────────────────────────────
echo ""
echo -e "${YELLOW}→ Extraindo zip...${NC}"

EXTRACT_DIR="$TARGET_DIR"
if [ -n "$SUBFOLDER" ]; then
  EXTRACT_DIR="$TARGET_DIR/$SUBFOLDER"
  mkdir -p "$EXTRACT_DIR"
fi

# Limpar conteúdo anterior (preservar .git)
find "$EXTRACT_DIR" -mindepth 1 -maxdepth 1 ! -name '.git' ! -name '.gitignore' -exec rm -rf {} +

# Extrair (macOS unzip ou Linux)
unzip -o "$ZIP_NAME" -d "$EXTRACT_DIR" > /dev/null 2>&1
echo -e "${GREEN}✓${NC} Zip extraído para $EXTRACT_DIR"

# Se o zip criou uma subpasta com o mesmo nome, mover conteúdo pra cima
INNER_DIR="$EXTRACT_DIR/Housemap Design System"
if [ -d "$INNER_DIR" ]; then
  echo "  Movendo conteúdo de subpasta interna..."
  shopt -s dotglob 2>/dev/null || true
  mv "$INNER_DIR"/* "$EXTRACT_DIR"/ 2>/dev/null || true
  rm -rf "$INNER_DIR"
fi

# ── 6. Commit e push ─────────────────────────────────────────
echo ""
echo -e "${YELLOW}→ Commitando e fazendo push...${NC}"

cd "$TARGET_DIR"
git add -A

# Verificar se há mudanças
if git diff --cached --quiet 2>/dev/null; then
  echo -e "${YELLOW}⚠ Nenhuma mudança detectada. Repo já está atualizado.${NC}"
  cd ..
  rm -rf "$TARGET_DIR"
  exit 0
fi

git commit -m "$COMMIT_MSG"
git push origin "$BRANCH"

echo ""
echo -e "${GREEN}✓ Push realizado com sucesso!${NC}"
echo -e "  Repo: ${YELLOW}$REPO_URL${NC}"
echo -e "  Branch: ${YELLOW}$BRANCH${NC}"
echo ""

# ── 7. Limpeza ────────────────────────────────────────────────
cd ..
rm -rf "$TARGET_DIR"
echo -e "${GREEN}✓${NC} Pasta temporária removida"

rm -f "$ZIP_NAME"
echo -e "${GREEN}✓${NC} Zip deletado: $ZIP_NAME"
echo ""
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Deploy concluído! 🎉${NC}"
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
echo ""
