#!/bin/bash

# Script para inicializar la base de datos y crear usuario administrador

echo "Esperando a que PostgreSQL esté listo..."
sleep 5

echo "Creando usuario administrador..."

python3 << END
from app.database import SessionLocal
from app.models import User
from app.auth import get_password_hash
import sys

try:
    db = SessionLocal()
    
    # Verificar si ya existe un usuario admin
    existing_admin = db.query(User).filter(User.username == "admin").first()
    
    if existing_admin:
        print("Usuario admin ya existe.")
        sys.exit(0)
    
    # Crear usuario administrador
    admin_user = User(
        email="admin@reportesinsitu.com",
        username="admin",
        hashed_password=get_password_hash("admin123"),
        full_name="Administrador",
        is_admin=True,
        is_active=True
    )
    
    db.add(admin_user)
    db.commit()
    db.refresh(admin_user)
    
    print("Usuario administrador creado exitosamente!")
    print("Username: admin")
    print("Password: admin123")
    print("⚠️  IMPORTANTE: Cambia esta contraseña en producción")
    
except Exception as e:
    print(f"Error al crear usuario administrador: {e}")
    sys.exit(1)
finally:
    db.close()

END
