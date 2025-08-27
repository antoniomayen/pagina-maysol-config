#!/bin/bash
# setup-maysol-docker.sh - Script para configurar todo el entorno Docker
# Versión: 2.1 - Actualizado con Nuxt (sin Astro)

echo "🚀 Configurando Granjas Maysol con Docker..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Función para mostrar estado
show_status() {
    echo -e "${BLUE}📊 Estado de los servicios:${NC}"
    echo ""
    echo -e "${CYAN}PostgreSQL + Adminer:${NC}"
    docker compose -f docker-compose-postgres.yml ps
    echo ""
    echo -e "${CYAN}Nginx Proxy Stack:${NC}"
    docker compose -f docker-compose-nginx-proxy.yml ps 2>/dev/null || echo "Stack nginx no está corriendo"
    echo ""
    echo -e "${CYAN}Servicios Legacy (separados):${NC}"
    docker compose -f back-maysol-page/docker-compose-strapi-dev.yml ps 2>/dev/null || echo "Strapi legacy no está corriendo"
    echo ""
}

# Función para crear red
create_network() {
    echo -e "${YELLOW}🌐 Creando red Docker maysol_page_network...${NC}"
    docker network create maysol_page_network 2>/dev/null || echo -e "${GREEN}Red ya existe${NC}"
    echo -e "${GREEN}✅ Red configurada${NC}"
}

# Función para iniciar PostgreSQL
start_postgres() {
    echo -e "${YELLOW}🐘 Iniciando PostgreSQL + Adminer...${NC}"
    docker compose -f docker-compose-postgres.yml up -d
    echo -e "${GREEN}✅ PostgreSQL iniciado en puerto 5435${NC}"
    echo -e "${GREEN}✅ Adminer disponible en http://localhost:8093${NC}"
}

# Función para verificar puertos
check_ports() {
    local port=$1
    local service=$2
    
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo -e "${RED}❌ El puerto $port está en uso por otro servicio.${NC}"
        echo -e "${YELLOW}💡 Para ver qué proceso lo usa: lsof -i :$port${NC}"
        echo -e "${YELLOW}💡 Para detener servicios: ./setup-maysol-docker.sh stop${NC}"
        return 1
    fi
    return 0
}

# Función para desarrollo con Nginx Proxy (RECOMENDADO)
dev_proxy_mode() {
    echo -e "${PURPLE}🛠️ Iniciando en modo desarrollo con Nginx Proxy...${NC}"
    echo -e "${CYAN}📋 Este modo incluye: PostgreSQL + Strapi + Nuxt + Nginx${NC}"
    
    # Verificar puertos libres
    if ! check_ports 8380 "Nginx Proxy"; then
        exit 1
    fi
    
    # Verificar que existe el archivo de configuración
    if [ ! -f "nginx-reverse-proxy.conf" ]; then
        echo -e "${RED}❌ No se encontró nginx-reverse-proxy.conf${NC}"
        echo -e "${YELLOW}💡 Asegúrate de tener el archivo de configuración nginx${NC}"
        exit 1
    fi
    
    if [ ! -f "docker-compose-nginx-proxy.yml" ]; then
        echo -e "${RED}❌ No se encontró docker-compose-nginx-proxy.yml${NC}"
        exit 1
    fi
    
    create_network
    start_postgres
    
    echo -e "${YELLOW}⏳ Esperando a que PostgreSQL esté listo...${NC}"
    sleep 10
    
    echo -e "${YELLOW}🌐 Iniciando stack completo con Nginx Proxy...${NC}"
    docker compose -f docker-compose-nginx-proxy.yml up --build
    
    # Este comando mostrará logs en tiempo real, cuando el usuario haga Ctrl+C se ejecutará lo siguiente:
    echo ""
    echo -e "${GREEN}🎉 Stack completo iniciado!${NC}"
    echo ""
    echo -e "${CYAN}🌐 URLs disponibles:${NC}"
    echo -e "  ${GREEN}🌟 Sitio completo:${NC} http://localhost:8380"
    echo -e "  ${GREEN}🔧 Strapi Admin:${NC} http://localhost:8380/admin"
    echo -e "  ${GREEN}📊 Strapi API:${NC} http://localhost:8380/api"
    echo -e "  ${GREEN}📁 Media Files:${NC} http://localhost:8380/uploads"
    echo -e "  ${GREEN}🐘 PostgreSQL:${NC} localhost:5435"
    echo -e "  ${GREEN}📋 Adminer:${NC} http://localhost:8093"
    echo ""
    echo -e "${YELLOW}💡 Para detener: Ctrl+C o ./setup-maysol-docker.sh stop${NC}"
}

# Función para producción con Nginx Proxy (RECOMENDADO)
prod_proxy_mode() {
    echo -e "${PURPLE}🚀 Iniciando en modo producción con Nginx Proxy...${NC}"
    
    # Verificar puertos libres  
    if ! check_ports 8380 "Nginx Proxy"; then
        exit 1
    fi
    
    create_network
    start_postgres
    
    echo -e "${YELLOW}⏳ Esperando a que PostgreSQL esté listo...${NC}"
    sleep 10
    
    echo -e "${YELLOW}🌐 Iniciando stack completo de producción...${NC}"
    # Verificar si existe archivo de producción
    if [ -f "docker-compose-nginx-proxy-prod.yml" ]; then
        docker compose -f docker-compose-nginx-proxy-prod.yml up -d --build
    else
        echo -e "${YELLOW}⚠️ No se encontró archivo de producción, usando desarrollo en background...${NC}"
        docker compose -f docker-compose-nginx-proxy.yml up -d --build
    fi
    
    echo ""
    echo -e "${GREEN}🎉 Stack de producción iniciado!${NC}"
    echo ""
    echo -e "${CYAN}🌐 URLs disponibles:${NC}"
    echo -e "  ${GREEN}🌟 Sitio completo:${NC} http://localhost:8380 (o https://granjasmaysol.com)"
    echo -e "  ${GREEN}🔧 Strapi Admin:${NC} http://localhost:8380/admin"
    echo -e "  ${GREEN}📊 Strapi API:${NC} http://localhost:8380/api"
    echo -e "  ${GREEN}📁 Media Files:${NC} http://localhost:8380/uploads"
    echo -e "  ${GREEN}🐘 PostgreSQL:${NC} localhost:5435"
    echo -e "  ${GREEN}📋 Adminer:${NC} http://localhost:8093"
    echo ""
    echo -e "${YELLOW}💡 Para detener: ./setup-maysol-docker.sh stop${NC}"
}

# Función para detener todo
stop_all() {
    echo -e "${YELLOW}⏹️ Deteniendo todos los servicios...${NC}"
    
    # Detener stack de nginx proxy
    if [ -f "docker-compose-nginx-proxy.yml" ]; then
        echo -e "${CYAN}Deteniendo stack nginx proxy...${NC}"
        docker compose -f docker-compose-nginx-proxy.yml down
    fi
    
    # Detener stack de producción si existe
    if [ -f "docker-compose-nginx-proxy-prod.yml" ]; then
        echo -e "${CYAN}Deteniendo stack nginx proxy (prod)...${NC}"
        docker compose -f docker-compose-nginx-proxy-prod.yml down 2>/dev/null
    fi
    
    # Detener servicios legacy (por si acaso)
    if [ -d "front-maysol-nuxt" ]; then
        echo -e "${CYAN}Deteniendo Nuxt legacy...${NC}"
        cd front-maysol-nuxt && docker compose -f docker-compose-nuxt-dev.yml down 2>/dev/null
        cd ..
    fi
    
    if [ -d "back-maysol-page" ]; then
        echo -e "${CYAN}Deteniendo Strapi legacy...${NC}"
        cd back-maysol-page && docker compose -f docker-compose-strapi-dev.yml down 2>/dev/null
        cd ..
    fi
    
    # Detener PostgreSQL (al final)
    echo -e "${CYAN}Deteniendo PostgreSQL...${NC}"
    docker compose -f docker-compose-postgres.yml down
    
    echo -e "${GREEN}✅ Todos los servicios detenidos${NC}"
}

# Función para limpiar
cleanup() {
    echo -e "${YELLOW}🧹 Limpiando contenedores y volúmenes...${NC}"
    stop_all
    echo -e "${CYAN}Limpiando sistema Docker...${NC}"
    docker system prune -f
    echo -e "${CYAN}Limpiando volúmenes huérfanos...${NC}"
    docker volume prune -f
    echo -e "${GREEN}✅ Limpieza completada${NC}"
}

# Función para logs
view_logs() {
    echo -e "${BLUE}📋 Selecciona qué logs ver:${NC}"
    echo "1) PostgreSQL"
    echo "2) Nginx Proxy Stack (todos)"
    echo "3) Solo Nginx"
    echo "4) Solo Strapi"
    echo "5) Solo Nuxt"
    echo "6) Legacy Strapi"
    read -p "Opción: " option
    
    case $option in
        1) docker compose -f docker-compose-postgres.yml logs -f ;;
        2) docker compose -f docker-compose-nginx-proxy.yml logs -f ;;
        3) docker logs -f maysol_nginx_proxy 2>/dev/null || echo "Nginx no está corriendo" ;;
        4) docker logs -f maysol_strapi_dev 2>/dev/null || echo "Strapi no está corriendo" ;;
        5) docker logs -f maysol_nuxt_dev 2>/dev/null || echo "Nuxt no está corriendo" ;;
        6) cd back-maysol-page && docker compose -f docker-compose-strapi-dev.yml logs -f ;;
        *) echo "Opción inválida" ;;
    esac
}

# Función para reiniciar solo nginx (útil para cambios de configuración)
reload_nginx() {
    echo -e "${YELLOW}🔄 Recargando configuración de Nginx...${NC}"
    if docker ps --format "table {{.Names}}" | grep -q "maysol_nginx_proxy"; then
        docker exec maysol_nginx_proxy nginx -s reload
        echo -e "${GREEN}✅ Nginx recargado${NC}"
    else
        echo -e "${RED}❌ Nginx no está corriendo${NC}"
        echo -e "${YELLOW}💡 Usa: ./setup-maysol-docker.sh dev-proxy${NC}"
    fi
}

# Función para reconstruir solo Nuxt (NUEVO)
rebuild_nextjs() {
    echo -e "${YELLOW}🔄 Reconstruyendo solo Next.js frontend...${NC}"
    
    if docker ps --format "table {{.Names}}" | grep -q "maysol_next_dev"; then
        echo -e "${CYAN}Deteniendo contenedor Next.js...${NC}"
        docker stop maysol_next_dev
        docker rm maysol_next_dev 2>/dev/null
    fi
    
    echo -e "${CYAN}Reconstruyendo Next.js con Tailwind...${NC}"
    docker compose -f docker-compose-nginx-proxy.yml build --no-cache nextjs-frontend
    
    echo -e "${CYAN}Iniciando Next.js...${NC}"
    docker compose -f docker-compose-nginx-proxy.yml up -d nextjs-frontend
    
    echo -e "${GREEN}✅ Next.js reconstruido y funcionando${NC}"
    echo -e "${CYAN}📋 Ver logs: docker logs -f maysol_next_dev${NC}"
    echo -e "${CYAN}🌐 URL: http://localhost:8380${NC}"
}

# FUNCIONES LEGACY (para compatibilidad)
start_strapi_legacy() {
    echo -e "${YELLOW}🔧 Iniciando Strapi (modo legacy)...${NC}"
    if [ ! -d "back-maysol-page" ]; then
        echo -e "${RED}❌ Directorio back-maysol-page no encontrado${NC}"
        exit 1
    fi
    cd back-maysol-page
    docker compose -f docker-compose-strapi-dev.yml up -d --build
    cd ..
    echo -e "${GREEN}✅ Strapi iniciado en puerto 1337${NC}"
}

start_nuxt_legacy() {
    echo -e "${YELLOW}⚡ Iniciando Nuxt (modo legacy)...${NC}"
    if [ ! -d "front-maysol-nuxt" ]; then
        echo -e "${RED}❌ Directorio front-maysol-nuxt no encontrado${NC}"
        exit 1
    fi
    cd front-maysol-nuxt
    if [ -f "docker-compose-nuxt-dev.yml" ]; then
        docker compose -f docker-compose-nuxt-dev.yml up -d --build
    else
        echo -e "${RED}❌ docker-compose-nuxt-dev.yml no encontrado${NC}"
        exit 1
    fi
    cd ..
    echo -e "${GREEN}✅ Nuxt iniciado${NC}"
}

# Menú principal
case "$1" in
    "setup")
        echo -e "${BLUE}🔧 Setup inicial...${NC}"
        create_network
        echo -e "${GREEN}✅ Setup completado${NC}"
        echo -e "${YELLOW}💡 Siguiente paso: ./setup-maysol-docker.sh dev-proxy${NC}"
        ;;
    "dev-proxy")
        dev_proxy_mode
        ;;
    "start-proxy"|"prod-proxy")
        prod_proxy_mode
        ;;
    "stop")
        stop_all
        ;;
    "restart")
        echo -e "${YELLOW}🔄 Reiniciando servicios...${NC}"
        stop_all
        sleep 5
        dev_proxy_mode
        ;;
    "reload-nginx")
        reload_nginx
        ;;
    "rebuild-next")
        rebuild-next
        ;;
    "logs")
        view_logs
        ;;
    "status")
        show_status
        ;;
    "clean")
        cleanup
        ;;
    "postgres")
        create_network
        start_postgres
        ;;
    # COMANDOS LEGACY (para compatibilidad)
    "strapi")
        create_network
        start_postgres
        sleep 10
        start_strapi_legacy
        ;;
    "nuxt"|"nuxt-dev")
        create_network
        start_nuxt_legacy
        ;;
    *)
        echo -e "${BLUE}Uso: $0 {comando}${NC}"
        echo ""
        echo -e "${PURPLE}🌟 COMANDOS RECOMENDADOS:${NC}"
        echo -e "  ${GREEN}dev-proxy${NC}     - Modo desarrollo con nginx proxy (TODO EN UNO)"
        echo -e "  ${GREEN}start-proxy${NC}   - Modo producción con nginx proxy (TODO EN UNO)"
        echo -e "  ${GREEN}stop${NC}          - Detener todos los servicios"
        echo -e "  ${GREEN}restart${NC}       - Reiniciar servicios"
        echo -e "  ${GREEN}reload-nginx${NC}  - Recargar configuración nginx"
        echo -e "  ${GREEN}rebuild-next${NC}  - Reconstruir solo el frontend Nuxt"
        echo ""
        echo -e "${CYAN}📊 MONITOREO:${NC}"
        echo -e "  ${GREEN}status${NC}        - Ver estado de contenedores"
        echo -e "  ${GREEN}logs${NC}          - Ver logs de servicios"
        echo ""
        echo -e "${YELLOW}🔧 CONFIGURACIÓN:${NC}"
        echo -e "  ${GREEN}setup${NC}         - Configuración inicial (crear red)"
        echo -e "  ${GREEN}clean${NC}         - Limpiar contenedores y volúmenes"
        echo ""
        echo -e "${CYAN}⚠️ COMANDOS LEGACY (servicios separados):${NC}"
        echo -e "  ${GREEN}postgres${NC}      - Solo PostgreSQL + Adminer"
        echo -e "  ${GREEN}strapi${NC}        - PostgreSQL + Strapi (legacy)"
        echo -e "  ${GREEN}nuxt${NC}          - Solo Nuxt (legacy)"
        echo ""
        echo -e "${GREEN}🌟 RECOMENDADO PARA EMPEZAR:${NC}"
        echo -e "  ${YELLOW}./setup-maysol-docker.sh setup${NC}"
        echo -e "  ${YELLOW}./setup-maysol-docker.sh dev-proxy${NC}"
        echo ""
        echo -e "${GREEN}⚡ PARA REBUILD CON TAILWIND:${NC}"
        echo -e "  ${YELLOW}./setup-maysol-docker.sh rebuild-next${NC}"
        echo ""
        echo -e "${CYAN}📋 URLs con nginx proxy:${NC}"
        echo -e "  🌐 Sitio completo: http://localhost:8380"
        echo -e "  🔧 Strapi Admin: http://localhost:8380/admin"
        echo -e "  📊 Strapi API: http://localhost:8380/api"
        echo -e "  🐘 PostgreSQL: localhost:5435"
        echo -e "  📋 Adminer: http://localhost:8093"
        exit 1
        ;;
esac