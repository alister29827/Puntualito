import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _code = '';
  bool _isLoading = false;
  String? _error;
  bool _obscureCode = true;

  void _login() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final url = 'http://192.168.0.17:8000/login/';
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': _username, 'password': _code}),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {
            'employee': {
              'name': data['full_name'],
              'code': data['code'],
              'username': data['username'],
            },
          },
        );
      } else {
        setState(() {
          _error = 'Usuario o contraseña incorrectos';
          _isLoading = false;
        });
      }
    } on TimeoutException {
      setState(() {
        _error = 'Tiempo de espera agotado. El servidor no responde.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudo conectar al servidor. Verifica tu red.';
        _isLoading = false;
      });
    }
  }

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
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo con letras 'AJ'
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
                            'AJ',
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
                        'Bienvenido a',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF6A7FDB),
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      Text(
                        'Puntualito',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263159),
                          letterSpacing: 1.2,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Usuario',
                          labelStyle: TextStyle(color: Color(0xFF6A7FDB)),
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: Color(0xFF6A7FDB),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Montserrat',
                        ),
                        onChanged: (v) => _username = v,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Ingrese su usuario'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Código',
                          labelStyle: TextStyle(color: Color(0xFF6A7FDB)),
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: Color(0xFF6A7FDB),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCode ? Icons.visibility_off : Icons.visibility,
                              color: Color(0xFF6A7FDB),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureCode = !_obscureCode;
                              });
                            },
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Montserrat',
                        ),
                        obscureText: _obscureCode,
                        onChanged: (v) => _code = v,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Ingrese su código' : null,
                      ),
                      const SizedBox(height: 30),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Colors.red,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    _login();
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF263159),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 10,
                            shadowColor: Color(0xFF6A7FDB).withOpacity(0.25),
                          ),
                          child: _isLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.login,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Iniciar sesión',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFamily: 'Montserrat',
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
