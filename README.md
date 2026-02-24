# Reportes InSitu

Sistema completo para gestión de reportes en campo con aplicación móvil Android y panel web de administración.

## 📋 Descripción

Aplicación completa que permite:
- **App Móvil (Flutter)**: Crear reportes en campo con fotos, audio y ubicación, con soporte offline
- **Panel Web (Angular)**: Visualizar y administrar reportes, exportar a PDF/Excel
- **API Backend (FastAPI)**: API REST con autenticación JWT y sincronización

## 🏗️ Arquitectura

```
05ReportesInSitu/
├── mobile-flutter/      # Aplicación móvil Flutter
├── web-angular/         # Panel web Angular
├── backend-api/         # API FastAPI (Python)
└── DOCs/               # Documentación
```

## 🚀 Instalación y Configuración

### Opción A: Con Docker (Recomendado para Producción) 🐳

#### Requisitos
- Docker Desktop instalado
- Docker Compose

#### Instalación Rápida

```powershell
# 1. Clonar el repositorio
git clone <tu-repositorio>
cd 05ReportesInSitu

# 2. Configurar variables de entorno
copy .env.docker.example .env
# Editar .env con valores seguros para producción

# 3. Construir y levantar todos los servicios
docker-compose up -d --build

# 4. Verificar que los servicios estén corriendo
docker-compose ps

# 5. Ver logs
docker-compose logs -f
```

La aplicación estará disponible en:
- **Frontend Web**: http://localhost
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **PostgreSQL**: localhost:5432

#### Crear Usuario Administrador

```powershell
# Ejecutar script de inicialización
docker-compose exec backend bash -c "chmod +x init_admin.sh && ./init_admin.sh"
```

Credenciales por defecto:
- **Usuario**: admin
- **Contraseña**: admin123
- ⚠️ **IMPORTANTE**: Cambiar en producción

#### Comandos Útiles de Docker

```powershell
# Detener todos los servicios
docker-compose down

# Detener y eliminar volúmenes (⚠️ elimina datos)
docker-compose down -v

# Ver logs de un servicio específico
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f postgres

# Reconstruir un servicio específico
docker-compose up -d --build backend

# Ejecutar comandos dentro de un contenedor
docker-compose exec backend bash
docker-compose exec postgres psql -U reportes_user -d reportes_insitu

# Ver estado de los contenedores
docker-compose ps
```

#### Modo Desarrollo con Docker

Para desarrollo con hot-reload:

```powershell
# Usar configuración de desarrollo
docker-compose -f docker-compose.dev.yml up -d

# En otra terminal, ejecutar Angular localmente
cd web-angular
npm install
npm start
```

### Opción B: Instalación Manual (Desarrollo Local)

### 1. Backend API (FastAPI)

#### Requisitos
- Python 3.9+
- PostgreSQL (o SQLite para desarrollo)

#### Instalación

```powershell
cd backend-api

# Crear entorno virtual
python -m venv venv
.\venv\Scripts\Activate.ps1

# Instalar dependencias
pip install -r requirements.txt

# Configurar variables de entorno
copy .env.example .env
# Editar .env con tus configuraciones

# Ejecutar servidor
python -m uvicorn main:app --reload
```

La API estará disponible en `http://localhost:8000`
Documentación: `http://localhost:8000/docs`

#### Crear primer usuario (desde Python)

```python
from app.auth import get_password_hash
from app.database import SessionLocal
from app.models import User

db = SessionLocal()
user = User(
    email="admin@example.com",
    username="admin",
    hashed_password=get_password_hash("admin123"),
    full_name="Administrador",
    is_admin=True
)
db.add(user)
db.commit()
```

### 2. Aplicación Móvil (Flutter)

#### Requisitos
- Flutter SDK 3.0+
- Android Studio
- Java JDK

#### Instalación

```powershell
cd mobile-flutter

# Instalar dependencias
flutter pub get

# Configurar URL del API
# Editar lib/config/api_config.dart con la URL de tu servidor

# Ejecutar en emulador/dispositivo
flutter run
```

#### Construcción APK

```powershell
flutter build apk --release
```

El APK se generará en `build/app/outputs/flutter-apk/app-release.apk`

### 3. Panel Web (Angular)

#### Requisitos
- Node.js 18+
- npm o yarn

#### Instalación

```powershell
cd web-angular

# Instalar dependencias
npm install

# Configurar URL del API
# Editar src/environments/environment.ts

# Ejecutar en desarrollo
npm start
```

La aplicación estará en `http://localhost:4200`

#### Construcción para producción

```powershell
npm run build
```

Los archivos se generarán en `dist/reportes-insitu-web`

## 📱 Funcionalidades

### App Móvil
- ✅ Autenticación de usuarios
- ✅ Crear reportes con título y descripción
- ✅ Capturar fotos desde la cámara o galería
- ✅ Grabar notas de audio
- ✅ Capturar ubicación GPS automáticamente
- ✅ Almacenamiento local (SQLite) para modo offline
- ✅ Sincronización automática cuando hay internet
- ✅ Ver historial de reportes
- ✅ Indicador visual de reportes sincronizados/pendientes

### Panel Web
- ✅ Autenticación de usuarios
- ✅ Dashboard con estadísticas
- ✅ Listado de todos los reportes
- ✅ Ver detalle de reportes
- ✅ Filtrar por estado
- 🚧 Exportar a PDF (en desarrollo)
- 🚧 Exportar a Excel (en desarrollo)
- ✅ PWA para funcionamiento offline

### Backend API
- ✅ Autenticación JWT
- ✅ CRUD completo de reportes
- ✅ Upload de imágenes y audio
- ✅ Sincronización de datos offline
- ✅ Endpoints RESTful
- ✅ Documentación automática (Swagger)

## 🔐 Seguridad

- Autenticación basada en JWT tokens
- Contraseñas hasheadas con bcrypt
- CORS configurado
- Validación de datos con Pydantic
- Almacenamiento seguro de tokens en Flutter

## 🗄️ Base de Datos

### Con Docker
PostgreSQL se configura automáticamente con Docker Compose.

### Sin Docker (Desarrollo)
Por defecto usa SQLite. No requiere configuración adicional.

### Sin Docker (Producción)
Instala PostgreSQL y configura en `.env`:

```env
DATABASE_URL=postgresql://user:password@localhost:5432/reportes_insitu
```

## 📝 API Endpoints

### Autenticación
- `POST /api/auth/register` - Registrar usuario
- `POST /api/auth/login` - Iniciar sesión
- `GET /api/auth/me` - Obtener usuario actual

### Reportes
- `GET /api/reports` - Listar reportes
- `POST /api/reports` - Crear reporte
- `GET /api/reports/{id}` - Ver reporte
- `PUT /api/reports/{id}` - Actualizar reporte
- `DELETE /api/reports/{id}` - Eliminar reporte

### Archivos
- `POST /api/files/upload-image/{report_id}` - Subir imagen
- `POST /api/files/upload-audio/{report_id}` - Subir audio

### Sincronización
- `POST /api/sync` - Sincronizar datos offline
- `GET /api/sync/status` - Estado de sincronización

## 🛠️ Desarrollo

### Variables de Entorno

#### Backend (.env)
```env
DATABASE_URL=postgresql://user:password@localhost:5432/reportes_insitu
SECRET_KEY=tu-clave-secreta-muy-segura
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
UPLOAD_DIR=./uploads
MAX_UPLOAD_SIZE=10485760
ALLOWED_ORIGINS=http://localhost:4200
```

#### Flutter (lib/config/api_config.dart)
```dart
static const String baseUrl = 'http://10.0.2.2:8000/api'; // Emulador Android
// static const String baseUrl = 'http://localhost:8000/api'; // iOS
// static const String baseUrl = 'https://tu-api.com/api'; // Producción
```

#### Angular (src/environments/environment.ts)
```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:8000/api'
};
```

## 📦 Tecnologías Utilizadas
PWA, Nginx
- **Infraestructura**: Docker, Docker Compose
- **Base de Datos**: PostgreSQL (producción), SQLite (desarrollotgreSQL, JWT
- **Mobile**: Flutter, SQLite, Provider, GoRouter
- **Web**: Angular 17, RxJS, Angular Material
- **Infraestructura**: Docker (opcional)

## 🤝 Contribuir

1. Fork el proyecto
2. Crea una rama (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Crea un Pull Request

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 👥 Autor

Daniel Collao

## 🐛 Reportar Problemas

Si encuentras algún problema, por favor crea un issue en el repositorio.

## 📮 Contacto

Para más información, contacta a través del repositorio.

---

## 📚 Documentación Adicional

- **[Guía de Despliegue en Producción](DOCs/DEPLOY.md)** - Instrucciones completas para deploy con Docker
- **[Inicio Rápido con Docker](DOCs/DOCKER-QUICKSTART.md)** - Comandos esenciales de Docker
- **[Configuración Flutter + Docker](DOCs/FLUTTER-DOCKER-CONFIG.md)** - Conectar app móvil al backend
- **[Tareas Pendientes](DOCs/PENDIENTES.md)** - Funcionalidades por implementar

## 🎯 Resumen de Comandos Docker

```powershell
# Inicio rápido (Windows)
.\start-docker.ps1

# Detener servicios
.\stop-docker.ps1

# Manual
docker-compose up -d          # Iniciar
docker-compose down           # Detener
docker-compose logs -f        # Ver logs
docker-compose ps             # Ver estado

# Crear usuario admin
docker-compose exec backend bash -c "chmod +x init_admin.sh && ./init_admin.sh"
```

## 🌟 Características Docker

- ✅ **Despliegue con un solo comando**
- ✅ **PostgreSQL incluido y configurado**
- ✅ **Volúmenes para persistencia de datos**
- ✅ **Nginx como reverse proxy**
- ✅ **Health checks automáticos**
- ✅ **Configuración separada dev/prod**
- ✅ **Scripts de backup incluidos**
