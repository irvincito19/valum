from app.database import SessionLocal
from app.models import User
from app.auth import get_password_hash
import sys

def seed():
    db = SessionLocal()
    try:
        # Verificar si ya existe el usuario
        admin = db.query(User).filter(User.username == "admin").first()
        if admin:
            # Actualizar contraseña y datos aunque ya exista (evita credenciales inválidas por DB previa)
            admin.hashed_password = get_password_hash("admin123")
            admin.email = "admin@valum.com"
            admin.full_name = "Administrador VALUM"
            db.commit()
            print("Usuario admin ya existía. Contraseña y datos actualizados correctamente.")
        else:
            new_user = User(
                username="admin",
                email="admin@valum.com",
                full_name="Administrador VALUM",
                hashed_password=get_password_hash("admin123")
            )
            db.add(new_user)
            db.commit()
            print("Usuario admin creado exitosamente.")

        print("Usuario: admin")
        print("Contraseña: admin123")
    except Exception as e:
        print(f"Error al crear el usuario: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    seed()

