import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Asegúrate de que la ruta a tu wifi_service.dart sea correcta.
import '../services/wifi_service.dart';

class AttendanceScreen extends StatefulWidget {
  final Map<String, dynamic> employee;

  AttendanceScreen({Key? key, Map<String, dynamic>? employee})
      : employee = employee ?? {},
        super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final WifiService wifiService = WifiService(
    companyNetwork: '192.168.0.', // Red de la empresa
  );

  // Estado de la UI y Conexión
  String _connectionStatus = 'Verificando conexión...';
  String _ipAddress = '';
  bool _isConnectedToCompanyWifi = false;
  Timer? _timer;
  String _registerMessage = '';
  String _manualNote = '';
  bool _isLoadingManual = false;
  bool _isWeb = kIsWeb;

  // Estado de la Lógica de Asistencia
  DateTime? _lastEntrada;
  Duration? _lastElapsed;
  bool _hasActiveEntry = false; // true cuando hay una entrada registrada sin salida

  @override
  void initState() {
    super.initState();
    _loadAndInitialize();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Orquesta la carga de estado y las comprobaciones iniciales.
  Future<void> _loadAndInitialize() async {
    await _loadLocalState();

    if (!_isWeb) {
      await _initAndCheckWifi();
      _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
        _checkWifiConnection();
      });
    } else {
      if (mounted) {
        setState(() {
          _connectionStatus = 'Modo Web: No se puede validar IP/WiFi.';
          _isConnectedToCompanyWifi = true; // Permite registro en web
        });
      }
    }
  }

  /// Carga el estado guardado localmente desde SharedPreferences.
  Future<void> _loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    final hasActiveEntry = prefs.getBool('hasActiveEntry') ?? false;
    final lastEntryString = prefs.getString('lastEntradaTimestamp');

    if (mounted) {
      setState(() {
        _hasActiveEntry = hasActiveEntry;
        if (lastEntryString != null) {
          _lastEntrada = DateTime.parse(lastEntryString);
        }
      });
    }
  }

  /// Guarda el estado de "entrada activa" en el almacenamiento local.
  Future<void> _saveActiveEntryState(DateTime entryTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasActiveEntry', true);
    await prefs.setString('lastEntradaTimestamp', entryTime.toIso8601String());
  }

  /// Limpia el estado de "entrada activa" del almacenamiento local.
  Future<void> _clearActiveEntryState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('hasActiveEntry');
    await prefs.remove('lastEntradaTimestamp');
  }

  /// Inicializa permisos y la primera verificación de WiFi.
  Future<void> _initAndCheckWifi() async {
    await _requestLocationPermission();
    await _checkWifiConnection();
  }

  /// Solicita permisos de ubicación si no están concedidos.
  Future<void> _requestLocationPermission() async {
    if (_isWeb) return;
    if (await Permission.location.isDenied) {
      await Permission.location.request();
    }
  }

  /// Verifica la conexión WiFi y actualiza el estado de la UI.
  Future<void> _checkWifiConnection() async {
    if (_isWeb || !mounted) return;
    final result = await wifiService.checkConnection();
    if (mounted) {
      setState(() {
        _isConnectedToCompanyWifi = result.isConnected;
        _connectionStatus = result.status;
        _ipAddress = result.ip;
      });
    }
  }

  /// Envía el registro de asistencia al servidor.
  Future<void> _markAttendance(String type) async {
    if (!mounted) return;
    setState(() {
      _isLoadingManual = true;
      _registerMessage = '';
    });

    if (!_isConnectedToCompanyWifi && !_isWeb) {
      setState(() {
        _registerMessage = 'Conéctate a la red de la empresa para registrar.';
        _isLoadingManual = false;
      });
      return;
    }

    final timestamp = DateTime.now();
    final String? currentIP = _isWeb ? 'WEB' : await wifiService.getCurrentIP();

    try {
      final url = 'http://192.168.0.17:8000/attendance/';
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "user_code": widget.employee['code'],
          "timestamp": timestamp.toIso8601String(),
          "ip": _ipAddress,
          "note": _manualNote,
          "type": type,
          "source_ip": currentIP,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (type == 'entrada') {
          await _saveActiveEntryState(timestamp);
          setState(() {
            _lastEntrada = timestamp;
            _hasActiveEntry = true;
            _registerMessage = '✅ Entrada registrada a las ${TimeOfDay.fromDateTime(timestamp).format(context)}';
          });
        } else if (type == 'salida') {
          final prefs = await SharedPreferences.getInstance();
          final lastEntryString = prefs.getString('lastEntradaTimestamp');
          DateTime? entryTime;
          if (lastEntryString != null) {
            entryTime = DateTime.parse(lastEntryString);
          }
          
          final elapsed = entryTime != null ? timestamp.difference(entryTime) : null;
          
          await _clearActiveEntryState();
          
          setState(() {
            _lastElapsed = elapsed;
            _hasActiveEntry = false;
            _lastEntrada = null;
            _registerMessage = '✅ Salida registrada a las ${TimeOfDay.fromDateTime(timestamp).format(context)}.\n' +
                (elapsed != null ? 'Tiempo trabajado: ${_formatDuration(elapsed)}' : '');
          });
        }
      } else {
        setState(() => _registerMessage = 'Error del servidor: ${response.body}');
      }
    } catch (e) {
      if (mounted) setState(() => _registerMessage = 'Error de conexión: $e');
    }

    if (mounted) {
      setState(() {
        _isLoadingManual = false;
        _manualNote = ''; // Limpiar la nota después de cada registro
      });
    }
  }

  /// Formatea una Duración a un string HH:MM:SS.
  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bool isWifiConnected = _isConnectedToCompanyWifi || _isWeb;
    final employeeName = widget.employee['name'] ?? 'Usuario';
    final employeeInitials = (employeeName.trim().isNotEmpty)
        ? employeeName.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'US';

    return Scaffold(
      appBar: AppBar(
        title: const Text('puntualito - Menú Principal'),
        centerTitle: true,
        backgroundColor: const Color(0xFF6A7FDB),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFE6ECFA),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Card(
                elevation: 14,
                color: const Color(0xFFF8F9FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFB6C6E5), Color(0xFF6A7FDB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.13),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        width: 70,
                        height: 70,
                        child: Center(
                          child: Text(
                            employeeInitials,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263159),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        employeeName,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF263159)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Código ${widget.employee['code'] ?? ''}',
                        style: TextStyle(fontSize: 15, color: Color(0xFF6A7FDB)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isWifiConnected ? Icons.wifi : Icons.wifi_off,
                    color: isWifiConnected ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _connectionStatus,
                      style: TextStyle(
                        color: isWifiConnected ? Colors.green[700] : Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (_ipAddress.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text('Tu IP: $_ipAddress', style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ),
              if (!isWifiConnected)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Conéctate a la red de la empresa para registrar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold),
                  ),
                ),
              const SizedBox(height: 12),
              if (_hasActiveEntry)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[300]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, color: Colors.green[700], size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Entrada registrada. Esperando salida.',
                        style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _manualNote),
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Nota/Justificación (opcional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (v) => _manualNote = v,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isLoadingManual || _hasActiveEntry || !isWifiConnected) ? null : () => _markAttendance('entrada'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6A7FDB),
                        disabledBackgroundColor: Colors.grey.withOpacity(0.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 6,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Registrar Entrada', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isLoadingManual || !_hasActiveEntry || !isWifiConnected) ? null : () => _markAttendance('salida'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFB6C6E5),
                        disabledBackgroundColor: Colors.grey.withOpacity(0.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 6,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text('Registrar Salida', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF263159))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_isLoadingManual)
                const CircularProgressIndicator(),
              if (_registerMessage.isNotEmpty)
                Card(
                  color: _registerMessage.contains('Error') ? Colors.red[50] : Colors.green[50],
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      _registerMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _registerMessage.contains('Error') ? Colors.red[900] : Colors.green[900],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}