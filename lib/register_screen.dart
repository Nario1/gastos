import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombreController = TextEditingController();
  final _dniController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _familiaController = TextEditingController();
  bool _isLoading = false;

  // Estilos de color consistentes con Login y Dashboard
  static const Color bgColor = Color(0xFF0D1217);
  static const Color cardColor = Color(0xFF1A222A);
  static const Color accentBlue = Color(0xFF2D8EFF);

  Future<void> _registrar() async {
    if (_nombreController.text.isEmpty ||
        _dniController.text.isEmpty ||
        _passController.text.isEmpty ||
        _familiaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Por favor, completa los campos obligatorios")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1️⃣ Crear referencia
      final docRef = FirebaseFirestore.instance.collection('usuarios').doc();

      // 2️⃣ Guardar usuario CON su ID
      await docRef.set({
        'usuarioId': docRef.id,
        'nombre': _nombreController.text.trim(),
        'dni': _dniController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passController.text,
        'familiaId': _familiaController.text
            .trim()
            .toLowerCase(), // Normalizado a minúsculas
      });

      if (!mounted) return;
      Navigator.pop(context); // Regresa al Login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text("¡Cuenta creada con éxito! Ya puedes iniciar sesión")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al registrar: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Crear Cuenta",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const Text(
                "Únete a tu grupo familiar para gestionar gastos",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 40),
              _inputField(
                  "Nombre completo", _nombreController, Icons.person_outline),
              _inputField("DNI", _dniController, Icons.badge_outlined,
                  isNumber: true),
              _inputField("Correo electrónico (Opcional)", _emailController,
                  Icons.email_outlined),
              _inputField(
                  "Contraseña", _passController, Icons.lock_open_outlined,
                  isPass: true),
              _inputField("Código de Familia", _familiaController,
                  Icons.group_work_outlined),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _registrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentBlue,
                    foregroundColor: Colors.white, // Letra blanca
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "REGISTRARSE",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isPass = false,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        obscureText: isPass,
        style: const TextStyle(color: Colors.white),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          filled: true,
          fillColor: cardColor,
          prefixIcon: Icon(icon, color: accentBlue, size: 22),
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
    );
  }
}
