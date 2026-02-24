from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form
from sqlalchemy.orm import Session
from typing import Optional
import os
import shutil
from pathlib import Path
import uuid
from datetime import datetime

from app.database import get_db
from app import models, schemas, auth

router = APIRouter()

UPLOAD_DIR = os.getenv("UPLOAD_DIR", "./uploads")
MAX_FILE_SIZE = int(os.getenv("MAX_UPLOAD_SIZE", 10485760))  # 10MB default

def save_upload_file(upload_file: UploadFile, destination: Path) -> int:
    """Guarda un archivo subido y retorna su tamaño"""
    try:
        with destination.open("wb") as buffer:
            file_size = 0
            while chunk := upload_file.file.read(8192):
                file_size += len(chunk)
                if file_size > MAX_FILE_SIZE:
                    destination.unlink()  # Eliminar archivo si excede el tamaño
                    raise HTTPException(
                        status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                        detail=f"El archivo excede el tamaño máximo permitido de {MAX_FILE_SIZE} bytes"
                    )
                buffer.write(chunk)
        return file_size
    finally:
        upload_file.file.close()

@router.post("/upload-image/{report_id}")
async def upload_image(
    report_id: int,
    file: UploadFile = File(...),
    description: Optional[str] = Form(None),
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    # Verificar que el reporte existe y pertenece al usuario
    report = db.query(models.Report).filter(models.Report.id == report_id).first()
    if not report:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Reporte no encontrado"
        )
    
    if report.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para agregar archivos a este reporte"
        )
    
    # Validar tipo de archivo
    allowed_types = ["image/jpeg", "image/jpg", "image/png", "image/gif", "image/webp"]
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Tipo de archivo no permitido. Permitidos: {', '.join(allowed_types)}"
        )
    
    # Generar nombre único para el archivo
    file_extension = Path(file.filename).suffix
    unique_filename = f"{uuid.uuid4()}{file_extension}"
    file_path = Path(UPLOAD_DIR) / "images" / unique_filename
    
    # Guardar archivo
    file_size = save_upload_file(file, file_path)
    
    # Crear registro en la base de datos
    db_image = models.ReportImage(
        report_id=report_id,
        filename=file.filename,
        file_path=f"uploads/images/{unique_filename}",
        file_size=file_size,
        mime_type=file.content_type,
        description=description
    )
    db.add(db_image)
    db.commit()
    db.refresh(db_image)
    
    return {
        "id": db_image.id,
        "filename": db_image.filename,
        "url": f"/{db_image.file_path}",
        "size": db_image.file_size
    }

@router.post("/upload-audio/{report_id}")
async def upload_audio(
    report_id: int,
    file: UploadFile = File(...),
    duration: Optional[int] = Form(None),
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    # Verificar que el reporte existe y pertenece al usuario
    report = db.query(models.Report).filter(models.Report.id == report_id).first()
    if not report:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Reporte no encontrado"
        )
    
    if report.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para agregar archivos a este reporte"
        )
    
    # Validar tipo de archivo
    allowed_types = ["audio/mpeg", "audio/mp3", "audio/wav", "audio/ogg", "audio/m4a", "audio/aac"]
    if file.content_type not in allowed_types:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Tipo de archivo no permitido. Permitidos: {', '.join(allowed_types)}"
        )
    
    # Generar nombre único para el archivo
    file_extension = Path(file.filename).suffix
    unique_filename = f"{uuid.uuid4()}{file_extension}"
    file_path = Path(UPLOAD_DIR) / "audio" / unique_filename
    
    # Guardar archivo
    file_size = save_upload_file(file, file_path)
    
    # Crear registro en la base de datos
    db_audio = models.ReportAudio(
        report_id=report_id,
        filename=file.filename,
        file_path=f"uploads/audio/{unique_filename}",
        file_size=file_size,
        duration=duration,
        mime_type=file.content_type
    )
    db.add(db_audio)
    db.commit()
    db.refresh(db_audio)
    
    return {
        "id": db_audio.id,
        "filename": db_audio.filename,
        "url": f"/{db_audio.file_path}",
        "size": db_audio.file_size,
        "duration": db_audio.duration
    }

@router.delete("/image/{image_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_image(
    image_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    image = db.query(models.ReportImage).filter(models.ReportImage.id == image_id).first()
    if not image:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Imagen no encontrada"
        )
    
    # Verificar permisos
    report = db.query(models.Report).filter(models.Report.id == image.report_id).first()
    if report.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para eliminar esta imagen"
        )
    
    # Eliminar archivo físico
    file_path = Path(image.file_path)
    if file_path.exists():
        file_path.unlink()
    
    # Eliminar registro de la base de datos
    db.delete(image)
    db.commit()
    return None

@router.delete("/audio/{audio_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_audio(
    audio_id: int,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    audio = db.query(models.ReportAudio).filter(models.ReportAudio.id == audio_id).first()
    if not audio:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Audio no encontrado"
        )
    
    # Verificar permisos
    report = db.query(models.Report).filter(models.Report.id == audio.report_id).first()
    if report.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para eliminar este audio"
        )
    
    # Eliminar archivo físico
    file_path = Path(audio.file_path)
    if file_path.exists():
        file_path.unlink()
    
    # Eliminar registro de la base de datos
    db.delete(audio)
    db.commit()
    return None
