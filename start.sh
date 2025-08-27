#!/bin/bash
# start.sh - Script legacy para iniciar servicios localmente
# NOTA: Este script es para desarrollo local (no Docker)

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

echo -e "${PURPLE}🚀 Iniciando Granjas Maysol (modo legacy)...${NC}"
echo ""
echo -e "${YELLOW}⚠️  AVISO: Este es el método legacy (local)${NC}"
echo -e "${GREEN}🌟 RECOMENDADO: ./setup-maysol-docker.sh dev-proxy${NC}"
echo -e "${BLUE}💡 El nuevo método incluye todo en Docker con nginx proxy${NC}"
echo ""

read -p "¿Continuar con el método legacy? (y/N): " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}✅ Usa el método recomendado:${NC}"
    echo -e "  ${YELLOW}./setup-maysol-docker.sh setup${NC}"
    echo -e "  ${YELLOW}./setup-maysol-docker.sh dev-proxy${NC}"
    exit 0
fi

# Iniciar PostgreSQL en Docker
echo -e "${BLUE}🐳 Iniciando PostgreSQL en Docker...${NC}"
docker compose -f docker-compose-postgres.yml up -d

# Esperar a que PostgreSQL esté listo
echo -e "${YELLOW}⏳ Esperando a que PostgreSQL esté listo...${NC}"
sleep 5

# Verificar y crear base de datos si es necesario
echo -e "${BLUE}🔧 Verificando base de datos...${NC}"
DB_EXISTS=$(docker compose -f docker-compose-postgres.yml exec -T postgres psql -U strapi -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='strapi_maysol';" 2>/dev/null)

if [ "$DB_EXISTS" != "1" ]; then
    echo -e "${YELLOW}🔨 Creando base de datos 'strapi_maysol'...${NC}"
    docker compose -f docker-compose-postgres.yml exec -T postgres psql -U strapi -d postgres -c "CREATE DATABASE strapi_maysol;"
fi

echo -e "${GREEN}✅ PostgreSQL está corriendo en Docker${NC}"

# Verificar si Node.js está instalado
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js no está instalado${NC}"
    echo -e "${YELLOW}💡 Instala Node.js 18 o 20 para usar este método${NC}"
    echo -e "${GREEN}🌟 O usa Docker: ./setup-maysol-docker.sh dev-proxy${NC}"
    exit 1
fi

# Verificar directorios
if [ ! -d "back-maysol-page" ]; then
    echo -e "${RED}❌ Directorio back-maysol-page no encontrado${NC}"
    exit 1
fi

if [ ! -d "front-maysol-page" ]; then
    echo -e "${RED}❌ Directorio front-maysol-page no encontrado${NC}"
    exit 1
fi

# Función para abrir terminal (solo macOS)
open_terminal() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        osascript <<EOF
tell application "Terminal"
    do script "cd '$1' && $2"
    activate
end tell
EOF
    else
        echo -e "${YELLOW}💡 Abre una nueva terminal y ejecuta:${NC}"
        echo -e "  ${GREEN}cd $1${NC}"
        echo -e "  ${GREEN}$2${NC}"
    fi
}

# Iniciar Strapi en una nueva terminal (o mostrar instrucciones)
echo -e "${BLUE}🔧 Iniciando Strapi backend...${NC}"
if [[ "$OSTYPE" == "darwin"* ]]; then
    open_terminal "$(pwd)/back-maysol-page" "npm run develop"
    echo -e "${GREEN}✅ Strapi iniciándose en nueva terminal${NC}"
else
    echo -e "${YELLOW}💡 En una nueva terminal, ejecuta:${NC}"
    echo -e "  ${GREEN}cd back-maysol-page${NC}"
    echo -e "  ${GREEN}npm install${NC} (si es la primera vez)"
    echo -e "  ${GREEN}npm run develop${NC}"
fi

# Esperar un poco
sleep 3

# Iniciar Astro en otra terminal (o mostrar instrucciones)
echo -e "${BLUE}🎨 Iniciando Astro frontend...${NC}"
if [[ "$OSTYPE" == "darwin"* ]]; then
    open_terminal "$(pwd)/front-maysol-page" "npm run dev -- --port 3006"
    echo -e "${GREEN}✅ Astro iniciándose en nueva terminal${NC}"
else
    echo -e "${YELLOW}💡 En otra terminal, ejecuta:${NC}"
    echo -e "  ${GREEN}cd front-maysol-page${NC}"
    echo -e "  ${GREEN}npm install${NC} (si es la primera vez)"
    echo -e "  ${GREEN}npm run dev -- --port 3006${NC}"
fi

echo ""
echo -e "${GREEN}🎉 Servicios iniciándose (modo legacy)!${NC}"
echo ""
echo -e "${BLUE}📊 URLs disponibles:${NC}"
echo -e "  🐳 PostgreSQL (Docker): ${GREEN}localhost:5435${NC}"
echo -e "  📋 Adminer: ${GREEN}http://localhost:8093${NC}"
echo -e "  🔧 Strapi Admin: ${GREEN}http://localhost:1337/admin${NC}"
echo -e "  🌐 Astro Frontend: ${GREEN}http://localhost:3006${NC}"
echo ""
echo -e "${YELLOW}⚠️  Para detener:${NC}"
echo -e "  - PostgreSQL: ${GREEN}docker compose -f docker-compose-postgres.yml down${NC}"
echo -e "  - Strapi/Astro: ${GREEN}Ctrl+C en cada terminal${NC}"
echo ""
echo -e "${PURPLE}🌟 RECOMENDACIÓN:${NC}"
echo -e "  ${GREEN}Para futuras sesiones usa: ./setup-maysol-docker.sh dev-proxy${NC}"
echo -e "  ${BLUE}Todo en Docker, una sola URL: http://localhost:8380${NC}"