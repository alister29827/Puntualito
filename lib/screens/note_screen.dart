import 'dart:math';
import 'package:flutter/material.dart';

class NoteScreen extends StatefulWidget {
  final Map<String, dynamic> employee;
  const NoteScreen({Key? key, required this.employee}) : super(key: key);

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  // El controlador ahora se maneja dentro del State para que no se reinicie.
  final TextEditingController _controller = TextEditingController();
  String _dailyMessage = '';

  // --- ¡Aquí puedes añadir tus propias frases! ---
  final List<String> _motivationalMessages = [
    "Tu actitud positiva es tu mayor fortaleza. ¡A por todas!",
    "Cada pequeño paso te acerca a un gran éxito. ¡Vamos con todo!",
    "Hoy es una nueva oportunidad para brillar. ¡Demuestra tu talento!",
    "La clave del éxito está en empezar, incluso si no te sientes listo.",
    "Tu trabajo y esfuerzo marcan la diferencia. ¡Sigue así!",
    "Cree en ti y en todo lo que eres. Hay algo dentro de ti que es más grande que cualquier obstáculo.",
    "Un día brillante depende más de tu actitud que del sol. ¡Que tengas un día genial!",
    "El éxito no es el final, el fracaso no es fatal: es el coraje de continuar lo que cuenta.",
    "Transforma los desafíos en oportunidades y los sueños en realidad.",
    "La perseverancia de hoy es el triunfo de mañana. ¡No te rindas!",
    "Eres una pieza clave en este equipo. ¡Gracias por tu dedicación!",
    "Que tu día esté lleno de logros y momentos de orgullo. ¡A disfrutarlo!",
  ];

  @override
  void initState() {
    super.initState();
    _setDailyMessage();
  }

  /// Selecciona un mensaje diferente cada día.
  void _setDailyMessage() {
    final now = DateTime.now(); // Martes, 5 de Agosto de 2025
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    
    // Lista de días en español
    const dayNames = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"];
    // now.weekday para Martes es 2. Restamos 1 para el índice 1.
    final todayName = dayNames[now.weekday - 1]; 

    // Usamos el día del año y el operador módulo para ciclar por los mensajes.
    final messageIndex = dayOfYear % _motivationalMessages.length;
    
    setState(() {
      _dailyMessage = "¡Feliz $todayName! ${_motivationalMessages[messageIndex]}";
    });
  }


  @override
  void dispose() {
    // Es importante desechar el controlador para liberar memoria.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notas y Motivación'),
        backgroundColor: const Color(0xFF6A7FDB), // Tono azul del tema anterior
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        centerTitle: false,
      ),
      backgroundColor: const Color(0xFFE6ECFA), // Tono de fondo del tema anterior
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- WIDGET DEL MENSAJE DEL DÍA ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6A7FDB), Color(0xFFB6C6E5).withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF6A7FDB).withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wb_sunny_outlined, color: Colors.white, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dailyMessage,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                '¿Necesitas dejar una nota, ${widget.employee['name']}?',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF263159), // Tono oscuro del tema anterior
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 6,
                  minLines: 4,
                  style: const TextStyle(fontSize: 17),
                  decoration: InputDecoration(
                    hintText: 'Escribe aquí tu justificación o comentario...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Lógica para enviar la nota
                    if (_controller.text.isNotEmpty) {
                      FocusScope.of(context).unfocus();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Nota enviada correctamente')),
                      );
                      // Aquí llamarías a tu función para guardar en el backend
                      // _markAttendance('nota', note: _controller.text);
                      _controller.clear();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Por favor, escribe una nota para enviar.')),
                      );
                    }
                  },
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  label: const Text('Enviar Nota', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A7FDB), // Tono azul del tema
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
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