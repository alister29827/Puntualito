import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final Map<String, dynamic> employee;
  const HomeScreen({Key? key, required this.employee}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6ECFA),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 18,
              color: const Color(0xFFF8F9FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 48,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                      width: 80,
                      height: 80,
                      child: Center(
                        child: Text(
                          (employee['name'] != null &&
                                  employee['name'].toString().trim().isNotEmpty)
                              ? employee['name']
                                    .toString()
                                    .trim()
                                    .split(' ')
                                    .map((e) => e[0])
                                    .take(2)
                                    .join()
                                    .toUpperCase()
                              : 'US',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF263159),
                            letterSpacing: 2,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Bienvenido,',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF6A7FDB),
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    Text(
                      employee['name'] ?? '',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263159),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Código de empleado: ${employee['code']}',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF6A7FDB),
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    const SizedBox(height: 32),
                    _HomeButton(
                      icon: Icons.fingerprint,
                      label: 'Registrar Asistencia',
                      color: Colors.green[400],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/attendance',
                          arguments: {'employee': employee},
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _HomeButton(
                      icon: Icons.schedule,
                      label: 'Ver Horario',
                      color: Colors.blue[400],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/schedule',
                          arguments: {'employee': employee},
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _HomeButton(
                      icon: Icons.note_alt,
                      label: 'Dejar Nota/Justificación',
                      color: Colors.orange[400],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/note',
                          arguments: {'employee': employee},
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _HomeButton(
                      icon: Icons.restaurant,
                      label: 'Ajuste de Horario (Almuerzo)',
                      color: Colors.purple[300],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/adjust',
                          arguments: {'employee': employee},
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _HomeButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
      ),
    );
  }
}
