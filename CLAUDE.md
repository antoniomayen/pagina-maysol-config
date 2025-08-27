# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Maysol farm products e-commerce website with:
- **Backend**: Strapi v5 CMS with TypeScript
- **Database**: PostgreSQL
- **Infrastructure**: Fully dockerized with Docker Compose
- **Business Domain**: Farm products (eggs, chickens, pigs, feed, accessories)

## Architecture

### Project Structure
```
pagina-maysol/
├── back-maysol-page/           # Strapi v5 backend
│   ├── src/api/product/        # Product API (main content type)
│   ├── config/                 # Strapi configuration files
│   ├── database/migrations/    # Database migrations
│   └── public/uploads/         # Media uploads
├── docker-compose-postgres.yml # PostgreSQL + Adminer setup
└── *.sh                       # Docker management scripts
```

### Content Types
- **Product**: Main content type with fields for name, description, price, category (huevos, gallinas, pollos, cerdos, alimentos, accesorios), images, and availability
- Categories are farm-specific: eggs, chickens, pigs, feed, accessories

### Database Configuration
- Multi-database support (PostgreSQL, MySQL, SQLite)
- Configured via environment variables
- Default: SQLite for development, PostgreSQL for production

## Development Commands

### Strapi Backend (back-maysol-page/)
```bash
# Development (with hot reload)
npm run dev                    # or npm run develop
npm run build                  # Build for production
npm run start                  # Start production server

# Strapi-specific
npm run console               # Strapi console
npm run deploy                # Deploy to Strapi Cloud
npm run upgrade               # Upgrade Strapi version
npm run upgrade:dry           # Check upgrade without applying
```

### Docker Development
```bash
# PostgreSQL database (run first)
docker-compose -f docker-compose-postgres.yml up -d

# Development mode (hot reload enabled)
cd back-maysol-page
docker-compose -f docker-compose-strapi-dev.yml up --build -d

# Production mode (optimized)
docker-compose -f docker-compose-strapi.yml up --build -d

# View logs
docker-compose -f docker-compose-strapi-dev.yml logs -f strapi-dev
```

### Database Access
- **Adminer UI**: http://localhost:8093
- **PostgreSQL Direct**: localhost:5435
- **Credentials**: user=strapi, password=strapi123, db=strapi_maysol

## API Endpoints

### Strapi URLs
- **Admin Panel**: http://localhost:1337/admin
- **API Base**: http://localhost:1337/api
- **Products API**: http://localhost:1337/api/products

### Product API Structure
Products have farm-specific categories and support both single image and image gallery, with blocks for rich content descriptions.

## Development Workflow

1. **Database Setup**: Start PostgreSQL container first
2. **Backend Development**: Use hot reload mode for active development
3. **Plugin Changes**: Require container rebuild (`docker-compose build --no-cache`)
4. **Content Changes**: No rebuild needed, changes persist in database

## Environment Configuration

Database and Strapi settings configured via environment variables. The codebase supports development with SQLite and production with PostgreSQL.

## Technical Stack

- **Runtime**: Node.js 20, TypeScript 5
- **Framework**: Strapi v5.19.0
- **Database**: PostgreSQL 15 (production), SQLite (development)
- **Container**: Docker with multi-stage builds
- **UI Libraries**: React 18, styled-components