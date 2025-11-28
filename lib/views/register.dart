import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class Register extends StatelessWidget {
  const Register({super.key});

  @override
  Widget build(BuildContext context) {
    final userC = TextEditingController();
    final passC = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: userC, decoration: const InputDecoration(labelText: 'Username Baru', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: passC, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru', border: OutlineInputBorder())),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () async {
                  if (userC.text.isNotEmpty && passC.text.isNotEmpty) {
                    await context.read<AuthController>().register(userC.text, passC.text);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil Daftar! Silakan Login')));
                    Navigator.pop(context);
                  }
                },
                child: const Text('DAFTAR', style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}