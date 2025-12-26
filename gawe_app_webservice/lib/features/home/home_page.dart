import 'package:flutter/material.dart';
import 'package:coba_1/services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _name = '';

  @override
  void initState() {
    super.initState();
    checkAuthAndLoad();
  }

  Future<void> checkAuthAndLoad() async {
    final token = await AuthService.getToken();
    if (token == null) {
      if (!mounted) return;
      // Tampilkan dialog yang menyarankan login atau register, lalu arahkan
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return AlertDialog(
            title: const Text('Harap Login'),
            content: const Text(
              'Anda harus masuk untuk mengakses halaman utama. Jika belum punya akun, silakan daftar.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pushReplacementNamed('/register');
                },
                child: const Text('Daftar'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pushReplacementNamed('/login');
                },
                child: const Text('Login'),
              ),
            ],
          );
        },
      );
      return;
    }

    final name = await AuthService.getUserName();
    if (!mounted) return;
    setState(() => _name = name ?? 'User');
  }

  void _logout() async {
    await AuthService.logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Hello, $_name', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed('/products'),
              child: const Text('Products'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _logout, child: const Text('Logout')),
          ],
        ),
      ),
    );
  }
}
