import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_config.dart';
import 'package:offery/pages/reset_password_page.dart';
import 'package:offery/styles/button_styles.dart';
import 'package:offery/pages/dashboard/dashboard_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  void initState() {
    super.initState();
    _checkAccessToken();
  }

  Future<void> _checkAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token != null && token.isNotEmpty) {
      // Navegar directamente al dashboard
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const DashboardPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
      });
    }
  }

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
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600),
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
                        labelText: 'Email Address',
                        errorText: _serverErrors['email']?.isNotEmpty == true
                            ? _serverErrors['email']!.first
                            : null,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _clearFieldError('email'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El correo electrónico es obligatorio';
                        }
                        final emailRegex = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'Por favor, ingrese un correo electrónico válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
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
                      style: mainButtonStyle,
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
                          : const Text('Login'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    const ResetPasswordPage(),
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
                                  var offsetAnimation = animation.drive(tween);
                                  return SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  );
                                },
                          ),
                        );
                      },
                      child: const Text('¿Olvidaste tu contraseña?'),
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
        // Mostrar respuesta en consola y pantalla antes de redirigir
        print('Login response: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login exitoso: ${response.body}'),
            duration: const Duration(days: 1), // Prácticamente indefinido
            action: SnackBarAction(
              label: 'Cerrar',
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
        // Guardar access_token en storage
        try {
          final data = jsonDecode(response.body);
          final accessToken = data['access_token'] ?? data['token'] ?? '';
          if (accessToken is String && accessToken.isNotEmpty) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('access_token', accessToken);
            print('Access token guardado en storage');
          } else {
            print('No se encontró access_token en la respuesta');
          }
        } catch (e) {
          print('Error al guardar access_token: $e');
        }
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const DashboardPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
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
