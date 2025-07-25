import 'package:flutter/material.dart';

class AdjustScreen extends StatefulWidget {
  final Map<String, dynamic> employee;
  const AdjustScreen({Key? key, required this.employee}) : super(key: key);

  @override
  State<AdjustScreen> createState() => _AdjustScreenState();
}

class _AdjustScreenState extends State<AdjustScreen> {
  final _formKey = GlobalKey<FormState>();
  final _minutosController = TextEditingController();
  final _motivoController = TextEditingController();
  bool _isLoading = false;
  String? _mensaje;

  @override
  void dispose() {
    _minutosController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _mensaje = null;
    });
    await Future.delayed(const Duration(seconds: 1)); // Simulación
    setState(() {
      _isLoading = false;
      _mensaje = 'Ajuste registrado correctamente.';
      _minutosController.clear();
      _motivoController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final nombre =
        widget.employee['full_name'] ?? widget.employee['name'] ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajuste de Horario (Almuerzo)'),
        backgroundColor: Colors.indigo,
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.indigo.shade100,
                        child: Icon(
                          Icons.person,
                          color: Colors.indigo,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Registra el ajuste de almuerzo para recuperar o adelantar horas:',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 18),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _minutosController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Minutos de almuerzo tomados',
                            prefixIcon: Icon(Icons.timer, color: Colors.indigo),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty)
                              return 'Ingrese los minutos';
                            final n = int.tryParse(v);
                            if (n == null || n < 0 || n > 120)
                              return 'Minutos inválidos';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _motivoController,
                          decoration: InputDecoration(
                            labelText: 'Motivo (opcional)',
                            prefixIcon: Icon(Icons.edit, color: Colors.indigo),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _submit,
                            icon: const Icon(Icons.save),
                            label: _isLoading
                                ? const Text('Guardando...')
                                : const Text('Registrar Ajuste'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        if (_mensaje != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _mensaje!,
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
