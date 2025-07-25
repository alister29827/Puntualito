
from fastapi import FastAPI, HTTPException, Depends
from sqlalchemy.orm import Session
import models, schemas, crud, database
from fastapi.middleware.cors import CORSMiddleware
from typing import Optional
from pydantic import BaseModel
from datetime import datetime
import uvicorn
import os
from fastapi.responses import FileResponse

# Initialize FastAPI app al principio
app = FastAPI()
database.init_db()

# Endpoint para descargar el reporte semanal
@app.get("/reporte/semanal")
def descargar_reporte_semanal():
    ruta_reporte = os.path.join(os.path.dirname(__file__), "reporte_semanal.csv")
    if not os.path.exists(ruta_reporte):
        with open(ruta_reporte, "w", encoding="utf-8") as f:
            f.write("usuario,semana,horas_trabajadas\nEjemplo,2025-W30,40\n")
    return FileResponse(ruta_reporte, media_type="text/csv", filename="reporte_semanal.csv")

# Endpoint para descargar el reporte mensual
@app.get("/reporte/mensual")
def descargar_reporte_mensual():
    ruta_reporte = os.path.join(os.path.dirname(__file__), "reporte_mensual.csv")
    if not os.path.exists(ruta_reporte):
        with open(ruta_reporte, "w", encoding="utf-8") as f:
            f.write("usuario,mes,horas_trabajadas\nEje3mplo,2025-07,160\n")
    return FileResponse(ruta_reporte, media_type="text/csv", filename="reporte_mensual.csv")

# Endpoint para descargar el reporte diario
@app.get("/reporte/diario")
def descargar_reporte_diario():
    ruta_reporte = os.path.join(os.path.dirname(__file__), "reporte_diario.csv")
    if not os.path.exists(ruta_reporte):
        with open(ruta_reporte, "w", encoding="utf-8") as f:
            f.write("usuario,fecha,entrada,salida\nEjemplo,2025-07-23,08:00,17:00\n")
    return FileResponse(ruta_reporte, media_type="text/csv", filename="reporte_diario.csv")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
def create_test_users():
    db = database.SessionLocal()
    users = [
        {"username": "Cielo", "password": "12345", "code": "10002", "full_name": "Cielo Pereche"},
        {"username": "Alixter", "password": "12346", "code": "10003", "full_name": "Alixter Vasquez"},
        {"username": "Tania", "password": "12347", "code": "10004", "full_name": "Tania Oliva"},
        {"username": "Carlos", "password": "12348", "code": "10005", "full_name": "Carlos Merino"},
        {"username": "Juan", "password": "12349", "code": "10006", "full_name": "Juan Carlos"},
        {"username": "Jenny", "password": "12350", "code": "10007", "full_name": "Jenny Parrilla"},
        {"username": "Adrian", "password": "12351", "code": "10008", "full_name": "Adrian Ruiz"},
        {"username": "Wilder", "password": "12352", "code": "10009", "full_name": "Wilder Julcahuanca"},
        {"username": "Franklyn", "password": "12353", "code": "10010", "full_name": "Franklyn Trelles"},
    ]

    for u in users:
        existing = db.query(models.User).filter(models.User.username == u["username"]).first()
        if not existing:
            user = models.User(**u)
            db.add(user)
    db.commit()
    db.close()

def get_db():
    db = database.SessionLocal()
    try:
        yield db
    finally:
        db.close()

class AttendanceRequest(BaseModel):
    user_code: str
    timestamp: datetime
    ip: str
    note: Optional[str] = None
    type: str  # Puede ser 'entrada' o 'salida'

# Endpoint para consultar el historial y horario del usuario
@app.get("/horario/{user_code}")
def get_user_schedule(user_code: str, db: Session = Depends(get_db)):
    user = crud.get_user_by_code(db, user_code)
    if not user:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")

    # Determinar grupo y reglas (debe ir antes de cualquier uso)
    grupo_25 = ["Cielo", "Franklyn"]
    horas_semana = 25 if user.username in grupo_25 else 48
    descanso_diario = 0 if user.username in grupo_25 else 1

    # Obtener todas las asistencias del usuario, ordenadas por fecha
    attendances = db.query(models.Attendance).filter(models.Attendance.user_id == user.id).order_by(models.Attendance.timestamp.asc()).all()
    # Si no hay asistencias, retornar historial vacío pero con datos del usuario
    if not attendances:
        return {
            "usuario": user.full_name,
            "grupo": "25h" if user.username in grupo_25 else "48h",
            "horas_semana": horas_semana,
            "descanso_diario": descanso_diario,
            "total_horas_trabajadas": 0,
            "historial": []
        }

    # Agrupar por día y sumar todos los periodos de entrada/salida
    from collections import defaultdict
    days = defaultdict(list)
    for att in attendances:
        date_str = att.timestamp.date().isoformat()
        days[date_str].append(att)

    # Calcular horas trabajadas por día y aplicar ajustes de almuerzo (solo grupo 48h)
    total_segundos = 0
    historial = []
    for fecha, registros in days.items():
        registros = sorted(registros, key=lambda x: x.timestamp)
        pares = []
        entradas_pendientes = []
        for r in registros:
            if r.type == "entrada":
                entradas_pendientes.append(r.timestamp)
            elif r.type == "salida" and entradas_pendientes:
                entrada = entradas_pendientes.pop(0)
                salida = r.timestamp
                pares.append((entrada, salida))
        for entrada in entradas_pendientes:
            pares.append((entrada, None))
        minutos_ajuste = 0
        if user.username not in grupo_25:
            ajustes = crud.get_adjustments_by_user_and_date(db, user.id, fecha)
            minutos_ajuste = sum(a.minutos for a in ajustes)
        segundos_trabajados = 0
        filas = []
        for entrada, salida in pares:
            if salida:
                diferencia = (salida - entrada).total_seconds()
                segundos = int(diferencia)
                horas = segundos // 3600
                minutos = (segundos % 3600) // 60
                segs = segundos % 60
                tiempo_str = f"{horas:02}:{minutos:02}:{segs:02}"
                segundos_trabajados += segundos
                horas_trabajadas_fila = round(segundos / 3600, 2)
            else:
                tiempo_str = "-"
                horas_trabajadas_fila = 0
            filas.append({
                "entrada": entrada.strftime("%H:%M:%S") if entrada else None,
                "salida": salida.strftime("%H:%M:%S") if salida else None,
                "tiempo_trabajado": tiempo_str,
                "horas_trabajadas": horas_trabajadas_fila
            })
        # Sumar ajuste en segundos
        segundos_trabajados += minutos_ajuste * 60
        horas = segundos_trabajados / 3600
        horas_trunc = round(horas, 2)
        if horas_trunc > descanso_diario:
            horas_trabajadas = round(horas_trunc - descanso_diario, 2)
            descanso_aplicado = descanso_diario
        else:
            horas_trabajadas = horas_trunc
            descanso_aplicado = 0
        horas_trabajadas = max(horas_trabajadas, 0)
        total_segundos += int(horas_trabajadas * 3600)
        historial.append({
            "fecha": fecha,
            "entradas_salidas": filas,
            "descanso": descanso_aplicado,
            "horas_trabajadas": horas_trabajadas,
            "tiempo_trabajado": _format_seconds(int(horas_trabajadas * 3600)),
            "segundos_trabajados": segundos_trabajados,
            "minutos_ajuste": minutos_ajuste
        })

    def _format_seconds(segundos):
        h = segundos // 3600
        m = (segundos % 3600) // 60
        s = segundos % 60
        return f"{h:02}:{m:02}:{s:02}"

    return {
        "usuario": user.full_name,
        "grupo": "25h" if user.username in grupo_25 else "48h",
        "horas_semana": horas_semana,
        "descanso_diario": descanso_diario,
        "total_horas_trabajadas": round(total_segundos / 3600, 2),
        "total_trabajado_hms": _format_seconds(total_segundos),
        "historial": historial
    }

# Endpoint para registrar ajuste de almuerzo
@app.post("/ajuste_almuerzo/")
def registrar_ajuste_almuerzo(adjustment: schemas.AdjustmentCreate, db: Session = Depends(get_db)):
    user = crud.get_user_by_code(db, adjustment.user_code)
    if not user:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    db_adjustment = crud.create_adjustment(db, user.id, adjustment)
    return {
        "id": db_adjustment.id,
        "user_id": db_adjustment.user_id,
        "fecha": db_adjustment.fecha,
        "minutos": db_adjustment.minutos,
        "motivo": db_adjustment.motivo
    }

@app.post("/attendance/")
def register_attendance(request: AttendanceRequest, db: Session = Depends(get_db)):
    user = crud.get_user_by_code(db, request.user_code)
    if not user:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    attendance = schemas.AttendanceCreate(
        type=request.type,
        note=request.note,
        timestamp=request.timestamp
    )
    db_attendance = crud.create_attendance(db, user.id, attendance)
    return {
        "id": db_attendance.id,
        "user_id": db_attendance.user_id,
        "timestamp": db_attendance.timestamp,
        "type": db_attendance.type,
        "note": db_attendance.note,
        "ip": request.ip
    }



# Endpoint para obtener la lista de trabajadores
@app.get("/trabajadores")
def get_trabajadores(db: Session = Depends(get_db)):
    users = db.query(models.User).all()
    return [
        {
            "id": u.id,
            "username": u.username,
            "code": u.code,
            "full_name": u.full_name
        }
        for u in users
    ]

# Endpoint para que el administrador vea todas las notas de todos los trabajadores
@app.get("/admin/notas")
def get_all_notes(db: Session = Depends(get_db)):
    attendances = db.query(models.Attendance).filter(models.Attendance.note != None).all()
    notas = []
    for att in attendances:
        if att.note:
            notas.append({
                "usuario": att.user.full_name if att.user else None,
                "user_code": att.user.code if att.user else None,
                "fecha": att.timestamp.strftime("%Y-%m-%d"),
                "hora": att.timestamp.strftime("%H:%M"),
                "nota": att.note
            })
    return notas

class LoginRequest(BaseModel):
    username: str
    password: str

# Endpoint de login
@app.post("/login/")
def login(request: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(models.User).filter(models.User.username == request.username).first()
    if not user or user.password != request.password:
        raise HTTPException(status_code=401, detail="Usuario o contraseña incorrectos")
    return {
        "id": user.id,
        "username": user.username,
        "code": user.code,
        "full_name": user.full_name
    }

@app.get("/")
def root():
    return {"message": "API puntualito funcionando correctamente"}

if __name__ == "__main__":
    # ¡IMPORTANTE CAMBIO AQUÍ!
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=False) # Pasamos la instancia 'app' directamente