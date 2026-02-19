import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _isLogin = true;

  void _submit() async {
    setState(() => _isLoading = true);
    final api = ApiService();
    try {
      if (_isLogin) {
        await api.login(_emailController.text, _passwordController.text);
      } else {
        await api.register(_nameController.text, _emailController.text, _passwordController.text);
        // Auto login after register or ask user to login
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration successful! Logging in...')));
            await api.login(_emailController.text, _passwordController.text);
        }
      }
      if (mounted) Navigator.of(context).pushReplacementNamed('/home');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isLogin ? 'Login failed' : 'Registration failed')));
    } finally {
     if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Login' : 'Signup')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (!_isLogin) TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Name')),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            SizedBox(height: 20),
            _isLoading 
                ? CircularProgressIndicator() 
                : ElevatedButton(onPressed: _submit, child: Text(_isLogin ? 'Login' : 'Register')),
            SizedBox(height: 10),
            TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(_isLogin ? 'Create new account' : 'I already have an account')
            )
          ],
        ),
      ),
    );
  }
}
