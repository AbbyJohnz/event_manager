
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DemoAccount {
  final String name;
  final String email;
  final String password;

  const DemoAccount({
    required this.name,
    required this.email,
    required this.password,
  });
}

class DemoAuthService {
  static const String _storageKey = 'event_manager_accounts';

  final Map<String, DemoAccount> _accounts = {};

  // Load registered accounts from local storage.
  Future<void> loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null || savedData.isEmpty) return;

    try {
      final List<dynamic> decoded = jsonDecode(savedData);

      _accounts.clear();

      for (final item in decoded) {
        final account = DemoAccount(
          name: item['name'] as String,
          email: item['email'] as String,
          password: item['password'] as String,
        );

        _accounts[account.email] = account;
      }
    } catch (error) {
      debugPrint('Error loading accounts: $error');
      _accounts.clear();
    }
  }

  // Save accounts to local storage.
  Future<void> _saveAccounts() async {
    final prefs = await SharedPreferences.getInstance();

    final data = _accounts.values.map((account) {
      return {
        'name': account.name,
        'email': account.email,
        'password': account.password,
      };
    }).toList();

    final saved = await prefs.setString(
      _storageKey,
      jsonEncode(data),
    );

    if (!saved) {
      throw StateError('Accounts could not be saved.');
    }
  }

  // Register a new account.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_accounts.containsKey(normalizedEmail)) {
      return 'This email is already registered.';
    }

    final account = DemoAccount(
      name: name.trim(),
      email: normalizedEmail,
      password: password,
    );

    _accounts[normalizedEmail] = account;

    try {
      await _saveAccounts();
      return null;
    } catch (error) {
      _accounts.remove(normalizedEmail);
      debugPrint('Registration error: $error');
      return 'Unable to save account. Please try again.';
    }
  }

  // Login using saved account details.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final account = _accounts[email.trim().toLowerCase()];

    if (account == null || account.password != password) {
      return null;
    }

    return account.name;
  }
}

class AuthScreen extends StatefulWidget {
  final DemoAuthService authService;
  final ValueChanged<String> onAuthenticated;

  const AuthScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegistering = false;
  bool _hidePassword = true;
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isRegistering) {
        final error = await widget.authService.register(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );

        if (!mounted) return;

        if (error != null) {
          _showMessage(error);
          return;
        }

        _showMessage(
          'Account created successfully. Please log in.',
        );

        setState(() {
          _isRegistering = false;
          _passwordController.clear();
          _confirmPasswordController.clear();
        });
      } else {
        final name = await widget.authService.login(
          email: _emailController.text,
          password: _passwordController.text,
        );

        if (!mounted) return;

        if (name == null) {
          _showMessage('Incorrect email or password.');
          return;
        }

        widget.onAuthenticated(name);
      }
    } catch (error) {
      if (mounted) {
        _showMessage('Something went wrong. Please try again.');
      }

      debugPrint('Authentication error: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleAuthMode() {
    setState(() {
      _isRegistering = !_isRegistering;
      _formKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.event_available_rounded,
                      size: 65,
                      color: Color(0xFF6750A4),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Event Manager',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292344),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _isRegistering
                          ? 'Create your account to get started'
                          : 'Sign in to manage your events',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 32),

                    if (_isRegistering) ...[
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Please enter your email';
                        }

                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())) {
                          return 'Enter a valid email address';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }

                        if (_isRegistering && value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }

                        return null;
                      },
                    ),

                    if (_isRegistering) ...[
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _hidePassword,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }

                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed:
                            _isSubmitting ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6750A4),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              const Color(0xFFB8ADD4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isRegistering
                                    ? 'Create Account'
                                    : 'Login',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed:
                          _isSubmitting ? null : _toggleAuthMode,
                      child: Text(
                        _isRegistering
                            ? 'Already have an account? Login'
                            : "Don't have an account? Register",
                      ),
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