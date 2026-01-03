import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const ProfileScreen({super.key, required this.userData});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Colores consistentes
  static const Color bgColor = Color(0xFF0D1217);
  static const Color cardColor = Color(0xFF1A222A);
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color textColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Mi Perfil",
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // --- CABECERA DE PERFIL ---
            _buildProfileHeader(),

            const SizedBox(height: 30),

            // --- SECCIÓN: INTEGRANTES DE LA FAMILIA ---
            _buildSectionTitle("Integrantes de la Familia"),
            const SizedBox(height: 12),
            _buildFamilyList(),

            const SizedBox(height: 40),

            // --- BOTÓN CERRAR SESIÓN ---
            _buildLogoutButton(context),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2B3C), Color(0xFF0D1217)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: accentBlue,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            widget.userData['nombre'] ?? "Usuario",
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: textColor),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "ID Familia: ${widget.userData['familiaId']}",
              style: const TextStyle(
                  color: accentBlue, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyList() {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .where('familiaId', isEqualTo: widget.userData['familiaId'])
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(30),
              child:
                  Center(child: CupertinoActivityIndicator(color: accentBlue)),
            );
          }
          final miembros = snapshot.data?.docs ?? [];

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: miembros.length,
            separatorBuilder: (context, index) =>
                Divider(color: Colors.white.withOpacity(0.05), height: 1),
            itemBuilder: (context, index) {
              var d = miembros[index].data() as Map<String, dynamic>;
              bool esYo = d['dni'] == widget.userData['dni'];

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: esYo
                      ? accentBlue.withOpacity(0.2)
                      : Colors.white.withOpacity(0.05),
                  child: Text(d['nombre'][0].toUpperCase(),
                      style: TextStyle(
                          color: esYo ? accentBlue : Colors.white70,
                          fontWeight: FontWeight.bold)),
                ),
                title: Text(d['nombre'],
                    style: const TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
                subtitle: Text(esYo ? "Tú" : "Integrante",
                    style: TextStyle(
                        color: textColor.withOpacity(0.5), fontSize: 12)),
                trailing: esYo
                    ? const Icon(CupertinoIcons.check_mark_circled_solid,
                        color: Colors.green, size: 22)
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: () => _confirmarCerrarSesion(context),
        icon: const Icon(CupertinoIcons.power),
        label: const Text("CERRAR SESIÓN",
            style: TextStyle(
                fontWeight: FontWeight.w800, letterSpacing: 1.1, fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
          foregroundColor: const Color(0xFFEF4444),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFEF4444), width: 1)),
        ),
      ),
    );
  }

  void _confirmarCerrarSesion(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro de que deseas salir de tu cuenta?"),
        actions: [
          CupertinoDialogAction(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false),
            child: const Text("Cerrar Sesión"),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
            color: textColor.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2),
      ),
    );
  }
}
