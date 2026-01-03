import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _dniController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  // Estilos de color para mantener consistencia con Dashboard/Stats
  static const Color bgColor = Color(0xFF0D1217);
  static const Color cardColor = Color(0xFF1A222A);
  static const Color accentBlue = Color(0xFF2D8EFF);

  void _iniciarSesion() async {
    if (_dniController.text.isEmpty || _passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, completa todos los campos")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      var result = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('dni', isEqualTo: _dniController.text)
          .where('password', isEqualTo: _passController.text)
          .get();

      if (result.docs.isNotEmpty) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(userData: result.docs.first.data()),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("DNI o Contraseña incorrectos")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al conectar: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono principal
              const Icon(Icons.account_balance_wallet_rounded,
                  size: 90, color: accentBlue),
              const SizedBox(height: 20),

              // Títulos
              const Text(
                "Gestión Familiar",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.5),
              ),
              const Text(
                "Controla tus gastos de forma inteligente",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 50),

              // Campo DNI
              TextField(
                controller: _dniController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Número de DNI",
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: cardColor,
                  prefixIcon:
                      const Icon(Icons.badge_outlined, color: accentBlue),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: accentBlue, width: 1.5),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Campo Contraseña
              TextField(
                controller: _passController,
                style: const TextStyle(color: Colors.white),
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: cardColor,
                  prefixIcon:
                      const Icon(Icons.lock_person_outlined, color: accentBlue),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: accentBlue, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Botón Iniciar Sesión (Corregido: Letra Blanca)
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _iniciarSesion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentBlue,
                    foregroundColor: Colors.white, // Letra blanca forzada
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 5,
                    shadowColor: accentBlue.withOpacity(0.3),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "INICIAR SESIÓN",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Botón Ir a Registro (Corregido: Letra Blanca)
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RegisterScreen()),
                ),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white70), // Letra blanca suave
                child: const Text(
                  "¿No tienes cuenta? Regístrate aquí",
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
