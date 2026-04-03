import 'package:tarea4/services/firebase/email_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final conEmail = TextEditingController();
  final conPass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final EmailAuth emailAuth = EmailAuth();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    InputDecoration _inputStyle(String label, IconData icon) {
      return InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      );
    }

    final txtEmail = TextFormField(
      controller: conEmail,
      keyboardType: TextInputType.emailAddress,
      decoration: _inputStyle('Email Address', Icons.email_outlined),
    );

    final txtPass = TextFormField(
      obscureText: true,
      controller: conPass,
      decoration: _inputStyle('Password', Icons.lock_outline),
    );

    final btnRegister = SizedBox(
      width: double.infinity,
      child: Material(
        color: colorScheme.primary, 
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            try {
              await emailAuth.login(conEmail.text, conPass.text).then((value) {
                //print("heyu");
                if(value){
                  Navigator.pushReplacementNamed(context, '/main');
                }
                //Navigator.pushReplacementNamed(context, '/main');
              });
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${e.toString()}')),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Submit',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onPrimary, 
                fontWeight: FontWeight.bold, 
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, 
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 350,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface, 
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Log In",
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontSize: 24, 
                  ),
                ),
                const SizedBox(height: 30),
                txtEmail,
                const SizedBox(height: 16),
                txtPass,
                const SizedBox(height: 24),
                btnRegister,
              ],
            ),
          ),
        ),
      ),
    );
  }
}