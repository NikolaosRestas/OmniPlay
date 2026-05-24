import 'package:flutter/material.dart';
import '../authararization/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  bool _isLogin = true; // Toggle between Login and Sign Up
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);

    String? res;
    if (_isLogin) {
      res = await AuthService().signInUser(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } else {
      res = await AuthService().signUpUser(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        username: _usernameController.text.trim(),
      );
    }

    if (res != "success" && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res!)));
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D1E),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isLogin ? 'OmniPlay' : 'Create Account',
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            if (!_isLogin)
              TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Username', filled: true, fillColor: Colors.white10)),
            const SizedBox(height: 10),

            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', filled: true, fillColor: Colors.white10)),
            const SizedBox(height: 10),

            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', filled: true, fillColor: Colors.white10)),
            const SizedBox(height: 20),

            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
              onPressed: _submit,
              child: Text(_isLogin ? 'Login' : 'Sign Up'),
            ),

            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(_isLogin ? 'Need an account? Sign Up' : 'Have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}