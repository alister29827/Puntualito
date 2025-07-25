import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ScheduleScreen extends StatefulWidget {
  // El widget recibe los datos del empleado.
  final Map<String, dynamic> employee;
  const ScheduleScreen({Key? key, required this.employee}) : super(key: key);

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // Variables de estado para manejar la carga, errores y los datos del horario.
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _scheduleData;

  @override
  void initState() {
    super.initState();
    // Al iniciar la pantalla, se buscan los datos del horario.
    _fetchSchedule();
  }

  // Método asíncrono para obtener los datos desde tu API.
  Future<void> _fetchSchedule() async {
    // Asegúrate de que la IP y el endpoint sean los correctos para tu backend.
    final url = Uri.parse(
      'http://192.168.0.91:8000/horario/${widget.employee['code']}',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Si la respuesta es exitosa (200 OK), decodificamos el JSON.
        setState(() {
          _scheduleData = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        // Si el servidor responde con un error.
        setState(() {
          _error = 'Error al cargar el horario: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      // Si ocurre un error de red (ej. sin internet, DNS, etc.).
      setState(() {
        _error = 'Error de conexión. Revisa tu red.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA), // Un color de fondo suave
      appBar: AppBar(
        title: const Text(
          'Horario Asignado',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBody(), // El cuerpo se construye en un método separado.
    );
  }

  /// Construye el cuerpo de la pantalla según el estado (carga, error, éxito).
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildErrorWidget(_error!);
    }
    if (_scheduleData == null) {
      return _buildErrorWidget('No se encontraron datos del horario.');
    }
    // Usamos SingleChildScrollView para permitir el desplazamiento si el contenido es largo.
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmployeeCard(_scheduleData!),
            const SizedBox(height: 20),
            _buildHistoryTitle(),
            const SizedBox(height: 10),
            _buildHistoryList(_scheduleData!['historial'] as List?),
          ],
        ),
      ),
    );
  }

  /// Card principal con la información del empleado y los totales.
  Widget _buildEmployeeCard(Map<String, dynamic> data) {
    // Calcula el total trabajado sumando todos los tiempos del historial.
    String totalTrabajado = _calcularTotalTrabajado(data['historial'] as List?);
    
    return Card(
      elevation: 4.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.indigo.shade100,
                  child: Icon(
                    Icons.person,
                    size: 32,
                    color: Colors.indigo.shade700,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['usuario'] ?? 'Nombre no disponible',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Grupo: ${data['grupo'] ?? 'N/A'}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoChip(
                  'Hrs. Semana',
                  data['horas_semana']?.toString() ?? 'N/A',
                  Icons.schedule,
                ),
                _buildInfoChip(
                  'Descanso Diario',
                  '${data['descanso_diario'] ?? 'N/A'}h',
                  Icons.free_breakfast,
                ),
                _buildInfoChip(
                  'Total Trabajado',
                  totalTrabajado,
                  Icons.functions,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Pequeño Chip para mostrar información clave.
  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.indigo, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.indigo,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  /// Título para la sección de historial.
  Widget _buildHistoryTitle() {
    return const Text(
      'Historial de Asistencia',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  /// Construye la lista de historial o un mensaje si está vacía.
  Widget _buildHistoryList(List<dynamic>? history) {
    if (history == null || history.isEmpty) {
      return _buildEmptyState();
    }
    
    // Usamos Column para construir la lista de widgets del historial.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: history.map((dia) {
        final fecha = dia['fecha'] ?? 'Sin fecha';
        final pares = (dia['entradas_salidas'] is List) 
            ? dia['entradas_salidas'] as List 
            : [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Muestra la fecha una vez por cada día
            Padding(
              padding: const EdgeInsets.only(bottom: 6.0, top: 10.0),
              child: Text(
                'Fecha: $fecha',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.indigo),
              ),
            ),
            if (pares.isEmpty)
              _buildNoRecordsCard()
            else
              ..._buildInOutCards(pares, dia),
            
            // Muestra el total trabajado del día al final de los registros de ese día.
            if (dia['tiempo_trabajado'] != null && pares.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 12.0, left: 4.0),
                child: Text('Total del día: ${dia['tiempo_trabajado']}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
              ),
          ],
        );
      }).toList(),
    );
  }

  // Genera las tarjetas para cada par de entrada/salida.
  List<Widget> _buildInOutCards(List<dynamic> pares, Map<String, dynamic> dia) {
    List<Widget> cards = [];
    for (var i = 0; i < pares.length; i++) {
      var par = pares[i];
      cards.add(
        Card(
          elevation: 2.0,
          margin: const EdgeInsets.only(bottom: 12.0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.login, color: Colors.green.shade400, size: 18),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Entrada: ${_formatearHora(par['entrada'])}')),
                    Icon(Icons.logout, color: Colors.red.shade400, size: 18),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Salida: ${_formatearHora(par['salida'])}')),
                  ],
                ),
                if (par['tiempo_trabajado'] != null && par['tiempo_trabajado'] != '-') ...[
                  const SizedBox(height: 8),
                  Text('Tiempo trabajado: ${par['tiempo_trabajado']}',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                ],
                // Muestra el descanso solo una vez, en la primera tarjeta del día.
                if (i == 0 && dia['descanso'] != null) ...[
                   const SizedBox(height: 8),
                   Row(
                    children: [
                      Icon(Icons.free_breakfast, color: Colors.amber.shade700, size: 18),
                      const SizedBox(width: 6),
                      Text('Descanso: ${dia['descanso']} h'),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ),
      );
    }
    return cards;
  }
  
  /// Widget para mostrar cuando no hay registros en un día específico.
  Widget _buildNoRecordsCard() {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
        child: Text('Sin registros de entrada/salida para este día.'),
      ),
    );
  }

  /// Suma todos los tiempos de trabajo de los pares y retorna el total en formato HH:mm:ss.
  String _calcularTotalTrabajado(List? historial) {
    if (historial == null) return '00:00:00';

    int totalSegundos = 0;
    for (var dia in historial) {
      final pares = (dia['entradas_salidas'] is List) ? dia['entradas_salidas'] as List : [];
      for (var par in pares) {
        final tiempo = par['tiempo_trabajado'];
        if (tiempo != null && tiempo != '-' && tiempo is String) {
          final partes = tiempo.split(':');
          if (partes.length == 3) {
            int horas = int.tryParse(partes[0]) ?? 0;
            int minutos = int.tryParse(partes[1]) ?? 0;
            int segundos = int.tryParse(partes[2]) ?? 0;
            totalSegundos += horas * 3600 + minutos * 60 + segundos;
          }
        }
      }
    }
    int horas = totalSegundos ~/ 3600;
    int minutos = (totalSegundos % 3600) ~/ 60;
    int segundos = totalSegundos % 60;
    return '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}:${segundos.toString().padLeft(2, '0')}';
  }

  /// Formatea la hora para mostrar solo HH:mm y maneja valores nulos.
  String _formatearHora(String? hora) {
    if (hora == null || hora == '-') {
      return 'N/A';
    }
    try {
      final parts = hora.split(':');
      if (parts.length >= 2) {
        return '${parts[0]}:${parts[1]}'; // Retorna solo HH:mm
      }
      return hora;
    } catch (e) {
      return 'N/A';
    }
  }

  /// Widget que se muestra cuando el historial está vacío.
  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off, size: 50, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay historial de asistencia disponible.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Widget para mostrar un error y permitir reintentar la carga.
  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _fetchSchedule();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.indigo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}