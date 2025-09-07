import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_config.dart';
import 'package:offery/pages/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final Map<String, List<String>> _serverErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Imagen del logo
                  Image.asset('web/logo.png', height: 120),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      errorText: _serverErrors['email']?.isNotEmpty == true
                          ? _serverErrors['email']!.first
                          : null,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => _clearFieldError('email'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El email es obligatorio';
                      }
                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!emailRegex.hasMatch(value)) {
                        return 'Ingrese un email válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      errorText: _serverErrors['password']?.isNotEmpty == true
                          ? _serverErrors['password']!.first
                          : null,
                    ),
                    obscureText: true,
                    onChanged: (_) => _clearFieldError('password'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'La contraseña es obligatoria';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            _clearAllServerErrors();
                            if (!_formKey.currentState!.validate()) return;
                            await _submitLogin();
                          },
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Ingresar'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        const RegisterPage(),
                                transitionsBuilder:
                                    (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      const begin = Offset(1.0, 0.0);
                                      const end = Offset.zero;
                                      const curve = Curves.easeInOut;

                                      var tween = Tween(
                                        begin: begin,
                                        end: end,
                                      ).chain(CurveTween(curve: curve));
                                      var offsetAnimation = animation.drive(
                                        tween,
                                      );

                                      return SlideTransition(
                                        position: offsetAnimation,
                                        child: child,
                                      );
                                    },
                              ),
                            );
                          },
                    child: const Text('Registrarse'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitLogin() async {
    setState(() => _isLoading = true);
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.endpoints['login']}',
    );

    try {
      final body = jsonEncode({
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      });

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        // Aquí podrías guardar el token, navegar, etc.
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Login exitoso')));
        // Navigator.of(context).pushReplacementNamed('/home');
      } else {
        try {
          final data = jsonDecode(response.body);
          if (data is Map) {
            if (data['errors'] is Map) {
              setState(() {
                _serverErrors.clear();
                (data['errors'] as Map).forEach((key, value) {
                  if (value is List)
                    _serverErrors[key] = List<String>.from(value);
                });
              });
            }
            final msg = data['message'] ?? data['error'] ?? null;
            if (msg != null) {
              _showGeneralError(msg.toString(), response.statusCode);
            } else if (_serverErrors.isEmpty) {
              _showGeneralError('Error al ingresar', response.statusCode);
            }
          } else {
            _showGeneralError('Error al ingresar', response.statusCode);
          }
        } catch (e) {
          _showGeneralError('Error al ingresar', response.statusCode);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error de red: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearFieldError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() {
        _serverErrors.remove(field);
      });
    }
  }

  void _clearAllServerErrors() {
    if (_serverErrors.isNotEmpty) {
      setState(() {
        _serverErrors.clear();
      });
    }
  }

  void _showGeneralError(String message, int? code) {
    final text = code != null ? '$message (Código: $code)' : message;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
