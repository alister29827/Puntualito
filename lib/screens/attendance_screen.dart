import 'package:flutter/material.dart';
import '../services/wifi_service.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:flutter/foundation.dart'; // <-- Para detectar si es web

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
    companyBssid: '28:f5:d1:ad:17:a6', // MAC del AP al que estás conectado
  );

  String _connectionStatus = 'Verificando conexión...';
  String _ipAddress = '';
  String _rawBssid = '';
  bool _isConnectedToCompanyWifi = false;
  bool _attendanceRegistered = false;
  Timer? _timer;
  String _registerMessage = '';
  String _manualNote = '';
  bool _isLoadingManual = false;
  String? _manualError;
  Map<String, dynamic>? _schedule;
  bool _isLoadingSchedule = false;
  bool _isWeb = kIsWeb;

  // Variables para el conteo de tiempo entre entrada y salida
  DateTime? _lastEntrada;
  Duration? _lastElapsed;

  @override
  void initState() {
    super.initState();
    if (!_isWeb) {
      _initAndCheckWifi();
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (!_attendanceRegistered) {
          _checkWifiConnection();
        }
      });
    } else {
      _connectionStatus = 'Modo Web: No se puede validar WiFi/MAC.';
      _isConnectedToCompanyWifi = true; // Permitir registro manual en web
    }
  }

  Future<void> _initAndCheckWifi() async {
    await _requestLocationPermission();
    await _checkWifiConnection();
  }

  Future<void> _requestLocationPermission() async {
    if (_isWeb) return;
    final status = await Permission.location.status;
    if (!status.isGranted) {
      await Permission.location.request();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkWifiConnection() async {
    if (_isWeb) return;
    final result = await wifiService.checkConnection();
    final isConnected = result.isConnected;
    final status = result.status;
    final ip = result.ip;
    String? rawBssid;
    try {
      rawBssid = await NetworkInfo().getWifiBSSID();
    } catch (_) {
      rawBssid = null;
    }
    if (mounted) {
      setState(() {
        _isConnectedToCompanyWifi = isConnected;
        _connectionStatus = status;
        _ipAddress = ip;
        _rawBssid = rawBssid ?? '';
      });
    }
  }

  Future<void> _markAttendance(String type) async {
    setState(() {
      _isLoadingManual = true;
      _registerMessage = '';
      _manualError = null;
    });
    if (!_isConnectedToCompanyWifi && !_isWeb) {
      setState(() {
        _registerMessage =
            'Conéctate a la red WiFi de la empresa para registrar tu asistencia.';
        _isLoadingManual = false;
      });
      return;
    }
    final timestamp = DateTime.now();
    final String? currentBssId = _isWeb
        ? 'WEB'
        : await wifiService.getCurrentBssid();
    try {
      final url = 'http://192.168.0.91:8000/attendance/'; // IP local corregida
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "user_code": widget.employee['code'],
          "timestamp": timestamp.toIso8601String(),
          "ip": _ipAddress,
          "note": _manualNote,
          "type": type,
          "bssid": currentBssId,
        }),
      );
      if (mounted) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          if (type == 'entrada') {
            setState(() {
              _lastEntrada = timestamp;
              _lastElapsed = null;
              _registerMessage =
                  'Asistencia de entrada registrada a las '
                  '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')} desde la IP: $_ipAddress\n✅ Registro guardado en el servidor.';
              _attendanceRegistered = true;
            });
          } else if (type == 'salida' && _lastEntrada != null) {
            final elapsed = timestamp.difference(_lastEntrada!);
            setState(() {
              _lastElapsed = elapsed;
              _registerMessage =
                  'Asistencia de salida registrada a las '
                  '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')} desde la IP: $_ipAddress\n' +
                  'Tiempo trabajado: ' + _formatDuration(elapsed) + '\n✅ Registro guardado en el servidor.';
              _attendanceRegistered = true;
            });
          } else {
            setState(() {
              _registerMessage =
                  'Asistencia de $type registrada a las '
                  '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')} desde la IP: $_ipAddress\n✅ Registro guardado en el servidor.';
              _attendanceRegistered = true;
            });
          }
        } else {
          setState(() {
            _registerMessage = 'Error: ${response.body}';
            _attendanceRegistered = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _registerMessage = 'Error de conexión: $e';
        _attendanceRegistered = false;
      });
    }
    setState(() {
      _isLoadingManual = false;
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return '$h:$m:$s';
  }

  Future<void> _getSchedule() async {
    setState(() {
      _isLoadingSchedule = true;
    });
    try {
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _schedule = {
          'turno': 'Mañana',
          'entrada': '08:00',
          'salida': '17:00',
          'almuerzo': '13:00 - 14:00',
          'acumuladas': '2h extra',
        };
        _isLoadingSchedule = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingSchedule = false;
      });
    }
  }


  void _showAdjustDialog() {
    String ajuste = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ajuste de Horario (Almuerzo/Recuperación)'),
          content: TextField(
            decoration: const InputDecoration(
              labelText:
                  'Describe tu ajuste (ej: tomé solo 30 min de almuerzo)',
            ),
            onChanged: (value) => ajuste = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _manualNote = ajuste;
                });
                Navigator.pop(context);
                _markAttendance('ajuste');
              },
              child: const Text('Registrar Ajuste'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showWifiWarning = !_isConnectedToCompanyWifi && !_isWeb;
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
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      // Logo con iniciales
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
                            (widget.employee['name'] != null &&
                                    widget.employee['name']
                                        .toString()
                                        .trim()
                                        .isNotEmpty)
                                ? widget.employee['name']
                                      .toString()
                                      .trim()
                                      .split(' ')
                                      .map((e) => e[0])
                                      .take(2)
                                      .join()
                                      .toUpperCase()
                                : 'US',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263159),
                              letterSpacing: 2,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.employee['name'] ?? '',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263159),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Código ${widget.employee['code'] ?? ''}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF6A7FDB),
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_rawBssid.isNotEmpty)
                Text(
                  'MAC WiFi detectada: $_rawBssid',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.deepPurple,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isConnectedToCompanyWifi ? Icons.wifi : Icons.wifi_off,
                    color: _isConnectedToCompanyWifi
                        ? Colors.green
                        : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isConnectedToCompanyWifi
                        ? 'Conectado a la red de la empresa'
                        : 'No conectado a la red de la empresa',
                    style: TextStyle(
                      color: _isConnectedToCompanyWifi
                          ? Colors.green[700]
                          : Colors.red[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
              if (_ipAddress.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    'Tu IP: $_ipAddress',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ),
              if (showWifiWarning)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Conéctate a la red WiFi de la empresa para registrar tu asistencia.',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              TextField(
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Nota/Justificación (opcional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (v) => setState(() => _manualNote = v),
              ),
              const SizedBox(height: 20),
              if (_manualError != null)
                Text(_manualError!, style: TextStyle(color: Colors.red)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoadingManual
                          ? null
                          : () => _markAttendance('entrada'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6A7FDB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isLoadingManual
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Registrar Entrada',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Montserrat',
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoadingManual
                          ? null
                          : () => _markAttendance('salida'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFB6C6E5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Registrar Salida',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                          color: Color(0xFF263159),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (_registerMessage.isNotEmpty)
                Card(
                  color: Colors.green[50],
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      _registerMessage,
                      style: TextStyle(
                        color: Colors.green[900],
                        fontFamily: 'Montserrat',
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
