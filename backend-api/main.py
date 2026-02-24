from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from sqlalchemy.orm import Session
import os
from dotenv import load_dotenv

from app.database import engine, get_db
from app import models
from app.routers import auth, users, reports, files, sync

# Cargar variables de entorno
load_dotenv()

# Crear tablas en la base de datos
models.Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="Reportes InSitu API",
    description="API para gestión de reportes en campo con soporte offline",
    version="1.0.0"
)

# Configurar CORS
origins = os.getenv("ALLOWED_ORIGINS", "").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Crear directorio de uploads si no existe
upload_dir = os.getenv("UPLOAD_DIR", "./uploads")
os.makedirs(upload_dir, exist_ok=True)
os.makedirs(f"{upload_dir}/images", exist_ok=True)
os.makedirs(f"{upload_dir}/audio", exist_ok=True)

# Servir archivos estáticos
app.mount("/uploads", StaticFiles(directory=upload_dir), name="uploads")

# Incluir routers
app.include_router(auth.router, prefix="/api/auth", tags=["Autenticación"])
app.include_router(users.router, prefix="/api/users", tags=["Usuarios"])
app.include_router(reports.router, prefix="/api/reports", tags=["Reportes"])
app.include_router(files.router, prefix="/api/files", tags=["Archivos"])
app.include_router(sync.router, prefix="/api/sync", tags=["Sincronización"])

@app.get("/")
def read_root():
    return {
        "message": "Reportes InSitu API",
        "version": "1.0.0",
        "docs": "/docs"
    }

@app.get("/health")
def health_check(db: Session = Depends(get_db)):
    try:
        # Verificar conexión a la base de datos
        db.execute("SELECT 1")
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=f"Database connection failed: {str(e)}"
        )
