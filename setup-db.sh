#!/bin/bash
# setup-db.sh - Script para configurar base de datos PostgreSQL
# Versión: 2.0 - Compatible con nginx proxy stack

echo "🔧 Configurando base de datos PostgreSQL..."

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Verificar que PostgreSQL esté corriendo
check_postgres() {
    if docker compose -f docker-compose-postgres.yml ps postgres | grep -q "running"; then
        return 0
    else
        return 1
    fi
}

# Iniciar PostgreSQL si no está corriendo
if ! check_postgres; then
    echo -e "${YELLOW}❌ PostgreSQL no está corriendo. Iniciándolo...${NC}"
    
    # Crear red si no existe
    echo -e "${BLUE}🌐 Verificando red Docker...${NC}"
    docker network create maysol_page_network 2>/dev/null || echo -e "${GREEN}Red ya existe${NC}"
    
    # Iniciar PostgreSQL
    docker compose -f docker-compose-postgres.yml up -d
    
    echo -e "${YELLOW}⏳ Esperando a que PostgreSQL esté listo...${NC}"
    sleep 10
    
    # Verificar nuevamente
    if ! check_postgres; then
        echo -e "${RED}❌ Error: No se pudo iniciar PostgreSQL${NC}"
        echo -e "${YELLOW}💡 Intenta: docker compose -f docker-compose-postgres.yml logs${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}✅ PostgreSQL está corriendo${NC}"

# Verificar si la base de datos existe
echo -e "${BLUE}📋 Verificando base de datos...${NC}"

DB_EXISTS=$(docker compose -f docker-compose-postgres.yml exec -T postgres psql -U strapi -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='strapi_maysol';" 2>/dev/null)

if [ "$DB_EXISTS" = "1" ]; then
    echo -e "${GREEN}✅ La base de datos 'strapi_maysol' ya existe${NC}"
else
    echo -e "${YELLOW}🔨 Creando base de datos 'strapi_maysol'...${NC}"
    
    # Intentar crear la base de datos
    if docker compose -f docker-compose-postgres.yml exec -T postgres psql -U strapi -d postgres -c "CREATE DATABASE strapi_maysol;" 2>/dev/null; then
        echo -e "${GREEN}✅ Base de datos 'strapi_maysol' creada exitosamente${NC}"
    else
        echo -e "${RED}❌ Error al crear la base de datos${NC}"
        echo -e "${YELLOW}💡 Verifica los logs: docker compose -f docker-compose-postgres.yml logs postgres${NC}"
        exit 1
    fi
fi

# Mostrar información de conexión
echo ""
echo -e "${GREEN}🎉 Base de datos lista para usar!${NC}"
echo ""
echo -e "${BLUE}📊 Información de conexión:${NC}"
echo -e "  Host: ${GREEN}localhost${NC}"
echo -e "  Puerto: ${GREEN}5435${NC}"
echo -e "  Base de datos: ${GREEN}strapi_maysol${NC}"
echo -e "  Usuario: ${GREEN}strapi${NC}"
echo -e "  Contraseña: ${GREEN}strapi123${NC}"
echo ""
echo -e "${BLUE}🔗 URLs disponibles:${NC}"
echo -e "  PostgreSQL: ${GREEN}postgresql://strapi:strapi123@localhost:5435/strapi_maysol${NC}"
echo -e "  Adminer: ${GREEN}http://localhost:8093${NC}"
echo ""
echo -e "${YELLOW}💡 Próximos pasos:${NC}"
echo -e "  1. ${GREEN}./setup-maysol-docker.sh dev-proxy${NC} - Iniciar stack completo"
echo -e "  2. ${GREEN}http://localhost:8380/admin${NC} - Configurar Strapi admin"
echo ""