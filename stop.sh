#!/bin/bash
# stop.sh - Script legacy para detener PostgreSQL
# Para el stack completo usa: ./setup-maysol-docker.sh stop

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

echo -e "${PURPLE}🛑 Deteniendo servicios...${NC}"
echo ""
echo -e "${YELLOW}⚠️  Este script solo detiene PostgreSQL (modo legacy)${NC}"
echo -e "${GREEN}💡 Para detener todo: ./setup-maysol-docker.sh stop${NC}"
echo ""

echo -e "${BLUE}🐘 Deteniendo PostgreSQL...${NC}"
docker compose -f docker-compose-postgres.yml down

echo -e "${GREEN}✅ PostgreSQL detenido${NC}"
echo ""
echo -e "${YELLOW}💡 Para detener Strapi y Astro:${NC}"
echo -e "  - Si están en Docker: ${GREEN}./setup-maysol-docker.sh stop${NC}"
echo -e "  - Si están en modo local: ${GREEN}Ctrl+C en sus terminales${NC}"
echo ""
echo -e "${PURPLE}🌟 RECOMENDACIÓN:${NC}"
echo -e "  ${GREEN}Usa ./setup-maysol-docker.sh dev-proxy para todo en Docker${NC}"