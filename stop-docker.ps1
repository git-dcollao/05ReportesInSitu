# Script para detener servicios Docker
# Ejecutar con: .\stop-docker.ps1

Write-Host "🛑 Deteniendo Reportes InSitu..." -ForegroundColor Yellow

# Parámetro para eliminar volúmenes
param(
    [switch]$RemoveVolumes
)

if ($RemoveVolumes) {
    Write-Host "⚠️  Deteniendo servicios y eliminando volúmenes (se perderán datos)..." -ForegroundColor Red
    docker-compose down -v
} else {
    Write-Host "Deteniendo servicios (los datos se mantendrán)..." -ForegroundColor Cyan
    docker-compose down
}

Write-Host "✅ Servicios detenidos" -ForegroundColor Green

if (-not $RemoveVolumes) {
    Write-Host "`n💡 Tip: Para eliminar también los datos, ejecuta:" -ForegroundColor Yellow
    Write-Host "   .\stop-docker.ps1 -RemoveVolumes" -ForegroundColor White
}
