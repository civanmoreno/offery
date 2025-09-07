import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:offery/styles/button_styles.dart';
import 'dart:convert';
import '../services/api_config.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _isLoading = false;
  final Map<String, List<String>> _serverErrors = {};
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40.0),

          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('web/logo.png', height: 120),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    errorText: _serverErrors['name']?.isNotEmpty == true
                        ? _serverErrors['name']!.first
                        : null,
                  ),
                  onChanged: (_) => _clearFieldError('name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El nombre es obligatorio';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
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
                    if (value.length < 8) {
                      return 'La contraseña debe tener al menos 8 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _repeatPasswordController,
                  decoration: InputDecoration(
                    labelText: 'Repetir contraseña',
                    errorText:
                        _serverErrors['password_confirmation']?.isNotEmpty ==
                            true
                        ? _serverErrors['password_confirmation']!.first
                        : null,
                  ),
                  obscureText: true,
                  onChanged: (_) => _clearFieldError('password_confirmation'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Debe repetir la contraseña';
                    }
                    if (value != _passwordController.text) {
                      return 'Las contraseñas no coinciden';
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
                          // Clear previous server errors before validating/submitting
                          _clearAllServerErrors();
                          if (!_formKey.currentState!.validate()) return;
                          await _submitRegistration();
                        },
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Registrarse'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('¿Ya tienes cuenta? Inicia sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.endpoints['register']}',
    );

    try {
      final body = jsonEncode({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
        'password_confirmation': _repeatPasswordController.text,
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Registro exitoso')));
        Navigator.of(context).pop();
      } else {
        // Try to parse structured errors (Laravel: message + errors)
        try {
          final data = jsonDecode(response.body);
          if (data is Map) {
            // Field-specific errors
            if (data['errors'] is Map) {
              setState(() {
                _serverErrors.clear();
                (data['errors'] as Map).forEach((key, value) {
                  if (value is List) {
                    _serverErrors[key] = List<String>.from(value);
                  }
                });
              });
            }

            // General message
            final msg = data['message'] ?? data['error'];
            if (msg != null) {
              _showGeneralError(msg.toString(), response.statusCode);
            } else if (_serverErrors.isEmpty) {
              _showGeneralError('Error en el registro', response.statusCode);
            }
          } else {
            _showGeneralError('Error en el registro', response.statusCode);
          }
        } catch (e) {
          _showGeneralError('Error en el registro', response.statusCode);
        }
      }
    } catch (e) {
      if (!mounted) return;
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
