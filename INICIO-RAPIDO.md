# 🚀 Inicio Rápido - Reportes InSitu

## ✅ Ya tienes Docker corriendo

Los servicios están activos en:
- **Web:** http://localhost:88
- **API:** http://localhost:8888
- **Docs:** http://localhost:8888/docs

**Credenciales:** `admin` / `admin123`

---

## 📱 Ejecutar App Móvil (Flutter)

### 1. Verificar que tienes Flutter instalado

```powershell
flutter doctor
```

Si no tienes Flutter, descarga desde: https://flutter.dev/docs/get-started/install/windows

### 2. Iniciar emulador Android

```powershell
# Listar emuladores disponibles
flutter emulators

# Iniciar un emulador (reemplaza con tu nombre de emulador)
flutter emulators --launch <nombre_emulador>

# O abre Android Studio > Device Manager > Play en un dispositivo
```

### 3. Ejecutar la app

```powershell
cd mobile-flutter
flutter pub get
flutter run
```

### 4. Login en la app móvil

Usa las mismas credenciales:
- **Usuario:** `admin`
- **Contraseña:** `admin123`

---

## 📝 Crear un reporte desde el móvil

1. En la app, presiona el botón **+** (Nuevo Reporte)
2. Completa el formulario:
   - **Título:** Ej. "Inspección Planta Norte"
   - **Descripción:** Ej. "Revisión mensual de instalaciones"
   - **Ubicación:** Se captura automáticamente con GPS
3. Opcional:
   - 📷 **Tomar foto:** Presiona el ícono de cámara
   - 🎤 **Grabar audio:** Presiona el ícono de micrófono (mantén presionado)
4. Presiona **"Guardar"**

El reporte se guarda localmente (funciona sin internet).

---

## 🔄 Sincronizar reportes

Si tienes conexión:
1. Presiona el botón de **sincronización** (↻)
2. Los reportes locales se suben al servidor
3. Verás una confirmación

---

## 🌐 Ver reportes en la web

1. Abre http://localhost:88
2. Login con `admin` / `admin123`
3. En el **Dashboard** verás:
   - Total de reportes
   - Reportes recientes
   - Usuarios activos

4. Para ver el listado completo (cuando lo implementemos):
   - Click en "Ver todos los reportes"
   - Verás tabla con todos los reportes sincronizados

---

## 🔧 Solución de problemas comunes

### La app no se conecta al backend

**Emulador Android:**
```dart
// mobile-flutter/lib/config/api_config.dart
static const String baseUrl = 'http://10.0.2.2:8888/api';
```

**Dispositivo físico en misma red WiFi:**
```powershell
# Averigua tu IP local
ipconfig
# Busca "Dirección IPv4" (ej: 192.168.1.100)
```

```dart
// Luego en api_config.dart:
static const String baseUrl = 'http://192.168.1.100:8888/api';
```

**iOS Simulator:**
```dart
static const String baseUrl = 'http://localhost:8888/api';
```

### Error de permisos (cámara, micrófono, ubicación)

En el emulador/dispositivo:
- Ve a **Configuración** > **Apps** > **reportes_insitu_mobile**
- Otorga todos los permisos (Cámara, Micrófono, Ubicación)

### Hot reload no funciona

```powershell
# Reinicia la app
r  # hot reload
R  # hot restart
q  # quit
```

---

## 📊 Verificar que todo funciona

### Test completo:

1. ✅ Backend corriendo: http://localhost:8888/docs
2. ✅ Frontend corriendo: http://localhost:88
3. ✅ Login en web exitoso
4. ✅ App móvil se ejecuta
5. ✅ Login en móvil exitoso
6. ✅ Crear reporte en móvil
7. ✅ Sincronizar
8. ✅ Ver reporte en dashboard web

---

## 🎯 Próximos pasos

Una vez que tengas reportes creados, puedo ayudarte a:

1. **Implementar la vista completa de reportes** en Angular
2. **Agregar exportación a PDF/Excel**
3. **Agregar gráficos y estadísticas**
4. **Mejorar el diseño del dashboard**
5. **Implementar filtros y búsqueda**

---

## 📚 Documentación completa

- [README.md](README.md) - Información general
- [DOCs/DOCKER-QUICKSTART.md](DOCs/DOCKER-QUICKSTART.md) - Comandos Docker
- [DOCs/FLUTTER-DOCKER-CONFIG.md](DOCs/FLUTTER-DOCKER-CONFIG.md) - Configuración detallada Flutter
- [DOCs/DEPLOY.md](DOCs/DEPLOY.md) - Despliegue en producción

---

**¿Necesitas ayuda?** Pregúntame cualquier cosa sobre:
- Configuración de Flutter
- Problemas de conexión
- Implementar nuevas funcionalidades
- Mejorar el diseño
