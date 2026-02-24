from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime

from app.database import get_db
from app import models, schemas, auth

router = APIRouter()

@router.post("/", response_model=schemas.SyncResponse)
async def sync_reports(
    sync_request: schemas.SyncRequest,
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """
    Sincroniza reportes offline con el servidor.
    - Recibe reportes creados/modificados en el cliente
    - Devuelve reportes nuevos/modificados en el servidor desde la última sincronización
    """
    synced_reports = []
    
    # Procesar reportes enviados por el cliente
    for report_data in sync_request.reports:
        # Buscar si ya existe un reporte con el mismo client_id
        existing_report = None
        if report_data.client_id:
            existing_report = db.query(models.Report).filter(
                models.Report.client_id == report_data.client_id,
                models.Report.user_id == current_user.id
            ).first()
        
        if existing_report:
            # Actualizar reporte existente
            for key, value in report_data.model_dump(exclude_unset=True).items():
                if key != 'client_id':
                    setattr(existing_report, key, value)
            existing_report.updated_at = datetime.utcnow()
            existing_report.synced_at = datetime.utcnow()
            db.commit()
            db.refresh(existing_report)
            synced_reports.append(existing_report)
        else:
            # Crear nuevo reporte
            db_report = models.Report(
                **report_data.model_dump(),
                user_id=current_user.id,
                synced_at=datetime.utcnow()
            )
            db.add(db_report)
            db.commit()
            db.refresh(db_report)
            synced_reports.append(db_report)
        
        # Log de sincronización
        sync_log = models.SyncLog(
            user_id=current_user.id,
            action="sync_completed",
            entity_type="report",
            entity_id=existing_report.id if existing_report else db_report.id,
            details=f"Reporte sincronizado: {report_data.title}"
        )
        db.add(sync_log)
    
    db.commit()
    
    # Obtener reportes del servidor modificados después de la última sincronización
    query = db.query(models.Report).filter(models.Report.user_id == current_user.id)
    
    if sync_request.last_sync:
        query = query.filter(models.Report.updated_at > sync_request.last_sync)
    
    server_reports = query.all()
    
    return schemas.SyncResponse(
        success=True,
        synced_reports=synced_reports,
        server_reports=server_reports,
        message=f"Sincronizados {len(synced_reports)} reportes. {len(server_reports)} reportes actualizados desde el servidor."
    )

@router.get("/status")
async def get_sync_status(
    current_user: models.User = Depends(auth.get_current_active_user),
    db: Session = Depends(get_db)
):
    """Obtiene el estado de sincronización del usuario"""
    last_sync = db.query(models.SyncLog).filter(
        models.SyncLog.user_id == current_user.id,
        models.SyncLog.action == "sync_completed"
    ).order_by(models.SyncLog.created_at.desc()).first()
    
    pending_count = db.query(models.Report).filter(
        models.Report.user_id == current_user.id,
        models.Report.synced_at == None
    ).count()
    
    return {
        "last_sync": last_sync.created_at if last_sync else None,
        "pending_sync_count": pending_count,
        "user_id": current_user.id
    }
