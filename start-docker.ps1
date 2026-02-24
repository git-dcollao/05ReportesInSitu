# Script de inicio rápido para Docker
# Ejecutar con: .\start-docker.ps1

Write-Host "🐳 Iniciando Reportes InSitu con Docker..." -ForegroundColor Cyan

# Verificar que Docker esté instalado
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Docker no está instalado. Por favor instala Docker Desktop." -ForegroundColor Red
    exit 1
}

# Verificar que Docker esté corriendo
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker no está corriendo. Por favor inicia Docker Desktop." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Docker está listo" -ForegroundColor Green

# Verificar si existe .env, sino crear desde ejemplo
if (-not (Test-Path ".env")) {
    Write-Host "📝 Creando archivo .env desde ejemplo..." -ForegroundColor Yellow
    Copy-Item ".env.docker.example" ".env"
    Write-Host "⚠️  Recuerda editar .env con valores seguros antes de producción" -ForegroundColor Yellow
}

# Construir y levantar servicios
Write-Host "🔨 Construyendo imágenes Docker..." -ForegroundColor Cyan
docker-compose build

Write-Host "🚀 Levantando servicios..." -ForegroundColor Cyan
docker-compose up -d

# Esperar a que los servicios estén listos
Write-Host "⏳ Esperando a que los servicios estén listos..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Verificar estado
Write-Host "`n📊 Estado de los servicios:" -ForegroundColor Cyan
docker-compose ps

# Mostrar URLs
Write-Host "`n✅ ¡Servicios iniciados!" -ForegroundColor Green
Write-Host "`nAccede a:" -ForegroundColor Cyan
Write-Host "  🌐 Frontend Web:     http://localhost:88" -ForegroundColor White
Write-Host "  🔧 Backend API:      http://localhost:8888" -ForegroundColor White
Write-Host "  📚 API Docs:         http://localhost:8888/docs" -ForegroundColor White
Write-Host "  🗄️  PostgreSQL:       localhost:5432" -ForegroundColor White

Write-Host "`n📌 Comandos útiles:" -ForegroundColor Yellow
Write-Host "  Ver logs:            docker-compose logs -f" -ForegroundColor White
Write-Host "  Detener servicios:   docker-compose down" -ForegroundColor White
Write-Host "  Reiniciar:           docker-compose restart" -ForegroundColor White
Write-Host "  Crear admin:         docker-compose exec backend bash -c 'chmod +x init_admin.sh && ./init_admin.sh'" -ForegroundColor White

Write-Host "`n🎉 ¡Todo listo! Puedes comenzar a usar la aplicación." -ForegroundColor Green
