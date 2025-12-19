import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/auth_service.dart';
import 'signup_screen.dart';
import 'home_screen.dart';
import 'loading_button.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;

  void showMsg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => loading = true);
    final auth = Provider.of<AuthService>(context, listen: false);
    try {
      await auth.signIn(email: emailCtrl.text.trim(), password: passCtrl.text.trim());
      // On success, Stream in main will navigate to Home
    } on Exception catch (e) {
      showMsg('Login failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cricket Pro - Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                children: [
                  Text('Welcome Back', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email required';
                      if (!v.contains('@')) return 'Enter valid email';
                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                    validator: (v) => (v == null || v.isEmpty) ? 'Password required' : null,
                  ),
                  SizedBox(height: 20),
                  LoadingButton(loading: loading, onPressed: _login, text: 'Login'),
                  SizedBox(height: 10),
                  TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SignUpScreen())), child: Text("Don't have an account? Sign up"))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
