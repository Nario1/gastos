import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

class HistoryScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  const HistoryScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826),
      appBar: AppBar(
        title: const Text(
          "Historial Familiar",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Filtramos estrictamente por familiaId
        stream: FirebaseFirestore.instance
            .collection('gastos')
            .where('familiaId', isEqualTo: userData['familiaId'])
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Error al cargar datos",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2D8EFF)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              DateTime fecha = (data['fecha'] is Timestamp)
                  ? (data['fecha'] as Timestamp).toDate()
                  : DateTime.now();

              // Formateo usando la librería intl oficial
              String fechaFormateada = DateFormat(
                'dd MMM, yyyy • hh:mm a',
              ).format(fecha);

              return _buildHistoryItem(
                context,
                doc.id,
                data,
                fechaFormateada,
                doc.reference,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    String id,
    Map<String, dynamic> data,
    String fecha,
    DocumentReference ref,
  ) {
    final double monto = (data['monto'] ?? 0.0).toDouble();
    final String categoria = data['categoria'] ?? 'Otros';

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.only(right: 25),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 35),
      ),
      onDismissed: (direction) => ref.delete(),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1C2331),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono más grande y estilizado
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF121826),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  _getIcon(categoria),
                  color: const Color(0xFF2D8EFF),
                  size: 32, // Tamaño agrandado
                ),
              ),
              const SizedBox(width: 16),
              // Información central
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['descripcion'] ?? categoria,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Por: ${data['usuarioNombre'] ?? 'Usuario'}",
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      fecha,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Monto destacado
              Text(
                "-\$${monto.toStringAsFixed(2)}",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 100,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 20),
          const Text(
            "Tu historial está vacío",
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String cat) {
    switch (cat) {
      case 'Alimentación':
        return Icons.restaurant_rounded;
      case 'Transporte':
        return Icons.directions_bus_rounded;
      case 'Hogar':
        return Icons.home_work_rounded;
      case 'Ocio':
        return Icons.sports_esports_rounded;
      case 'Servicios':
        return Icons.bolt_rounded;
      default:
        return Icons.account_balance_wallet_rounded;
    }
  }
}
