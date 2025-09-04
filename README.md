📱 Puntualito - Sistema de Control de Asistencia
Aplicación móvil desarrollada en Flutter para el registro y control de asistencia de empleados

📋 Descripción del Proyecto
Puntualito es una aplicación móvil multiplataforma que permite a los empleados registrar su entrada y salida del trabajo de manera segura y eficiente. La aplicación valida que el empleado esté conectado a la red empresarial y mantiene un registro completo del historial de asistencia.

🏗️ Arquitectura del Sistema
Stack Tecnológico
Frontend: Flutter (Dart) - Aplicación móvil multiplataforma
Backend: FastAPI (Python) - API REST
Base de Datos: SQLite/PostgreSQL
Comunicación: HTTP/HTTPS con JSON
Persistencia Local: SharedPreferences
Patrón de Arquitectura
Frontend: Clean Architecture con separación de capas
Backend: API REST con endpoints específicos
Comunicación: Cliente-Servidor usando HTTP requests
📁 Estructura del Proyecto
puntualito/
├── lib/                          # Código fuente principal
│   ├── main.dart                 # Punto de entrada de la aplicación
│   ├── models/                   # Modelos de datos
│   │   └── employee.dart         # Modelo del empleado
│   ├── screens/                  # Pantallas de la UI
│   │   ├── login_screen.dart     # Autenticación de usuarios
│   │   ├── home_screen.dart      # Menú principal
│   │   ├── attendance_screen.dart # Registro de asistencia
│   │   ├── schedule_screen.dart  # Horarios e historial
│   │   ├── note_screen.dart      # Pantalla de relajación
│   │   └── adjust_screen.dart    # Configuraciones
│   └── services/                 # Servicios y lógica de negocio
│       └── wifi_service.dart     # Validación de red WiFi
├── android/                      # Configuración Android
├── ios/                          # Configuración iOS
├── web/                          # Configuración Web
└── build/                        # Archivos compilados (APKs)

🚀 Funcionalidades Principales
✅ Autenticación Segura
Login con código de empleado y contraseña
Validación de credenciales contra API backend
✅ Control de Asistencia
Registro de entrada y salida
Validación de red empresarial (192.168.0.x)
Persistencia de estado entre sesiones
Cálculo automático de tiempo trabajado
✅ Historial y Reportes
Visualización completa del historial de asistencia
Cálculo de horas trabajadas por día y totales
Información de descansos y horarios asignados
✅ Pausa Activa
Juego de tres en raya para momentos de descanso
Interfaz de relajación para empleados
✅ Configuraciones
Ajustes de la aplicación
Gestión de preferencias del usuario
🌐 API Endpoints
Autenticación
POST http://192.168.0.91:8000/login/
Content-Type: application/json

{
  "user_code": "codigo_empleado",
  "password": "contraseña"
}
Registro de Asistencia
POST http://192.168.0.91:8000/attendance/
Content-Type: application/json

{
  "user_code": "codigo_empleado",
  "timestamp": "2025-08-05T12:00:00",
  "ip": "192.168.0.176",
  "note": "Nota opcional",
  "type": "entrada|salida",
  "source_ip": "IP_dispositivo"
}
Consulta de Horarios

```mermaid
graph TD
    A[Login Screen] --> B[Validación de Credenciales]
    B --> C[Home Screen]
    C --> D[Attendance Screen]
    C --> E[Schedule Screen]
    C --> F[Note Screen]
    C --> G[Adjust Screen]
    D --> H[Validación de Red WiFi]
    H --> I[Registro de Entrada/Salida]
    I --> J[Actualización de Estado Local]
```

📦 Dependencias Principales
````yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.1                    # Comunicación HTTP con API
  shared_preferences: ^2.2.3     # Persistencia local de datos
  permission_handler: ^11.3.1    # Gestión de permisos del dispositivo
  network_info_plus: ^5.0.3      # Información de conectividad de red
````
🔒 Seguridad y Validaciones
Validación de Red
```dart
// Verificación automática de conexión a red empresarial
class WifiService {
  final String companyNetwork = '192.168.0.';
  
  Future<ConnectionResult> checkConnection() async {
    // Valida IP dentro del rango empresarial
  }
}
```
Persistencia Segura
```dart
// Manejo de estado local con SharedPreferences
Future<void> _saveActiveEntryState(DateTime entryTime) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('hasActiveEntry', true);
  await prefs.setString('lastEntradaTimestamp', entryTime.toIso8601String());
}
```
