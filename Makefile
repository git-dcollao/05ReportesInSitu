# Makefile para comandos comunes

.PHONY: help build up down restart logs clean backup

help:
	@echo "Comandos disponibles:"
	@echo "  make build      - Construir imágenes Docker"
	@echo "  make up         - Levantar servicios"
	@echo "  make down       - Detener servicios"
	@echo "  make restart    - Reiniciar servicios"
	@echo "  make logs       - Ver logs"
	@echo "  make clean      - Limpiar recursos Docker"
	@echo "  make backup     - Crear backup de base de datos"
	@echo "  make dev        - Modo desarrollo"

build:
	docker-compose build

up:
	docker-compose up -d

down:
	docker-compose down

restart:
	docker-compose restart

logs:
	docker-compose logs -f

clean:
	docker-compose down -v
	docker system prune -f

backup:
	@echo "Creando backup..."
	docker-compose exec -T postgres pg_dump -U reportes_user reportes_insitu > backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "Backup completado"

dev:
	docker-compose -f docker-compose.dev.yml up -d
	@echo "Servicios en modo desarrollo iniciados"
	@echo "Backend: http://localhost:8000"
	@echo "Docs: http://localhost:8000/docs"

init-admin:
	docker-compose exec backend bash -c "chmod +x init_admin.sh && ./init_admin.sh"
