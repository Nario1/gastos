import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  final Function(int) onTabSelected;

  const DashboardScreen({
    super.key,
    required this.userData,
    required this.onTabSelected,
  });

  // Identificador dinámico para Firebase (ej: "2024-01")
  String get _mesActualId => DateFormat('yyyy-MM').format(DateTime.now());

  // Nombre del mes para la UI (ej: "ENERO")
  String get _nombreMesActual =>
      DateFormat('MMMM', 'es').format(DateTime.now()).toUpperCase();

  // ID del documento de presupuesto según el mes en curso
  String get _presupuestoDocId => '${userData['familiaId']}_$_mesActualId';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: NetworkImage(
              'https://ui-avatars.com/api/?name=${userData['nombre']}&background=random',
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Bienvenido,",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            Text(
              userData['nombre'] ?? "Usuario",
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('gastos')
            .where('familiaId', isEqualTo: userData['familiaId'])
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF3B82F6)));
          }

          final docs = snapshot.data!.docs;
          double totalGastadoMesActual = 0;
          Map<String, double> gastosPorCategoria = {};

          // --- FILTRO LÓGICO DE RESETEO MENSUAL ---
          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final timestamp = data['fecha'] as Timestamp?;

            if (timestamp != null) {
              DateTime fechaGasto = timestamp.toDate();
              String mesGasto = DateFormat('yyyy-MM').format(fechaGasto);

              // Solo sumamos si el gasto pertenece al mes y año actual (Reset automático cada mes)
              if (mesGasto == _mesActualId) {
                double monto = (data['monto'] ?? 0).toDouble();
                totalGastadoMesActual += monto;

                String cat = data['categoria'] ?? 'Otros';
                gastosPorCategoria[cat] =
                    (gastosPorCategoria[cat] ?? 0) + monto;
              }
            }
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('presupuestos')
                .doc(_presupuestoDocId)
                .snapshots(),
            builder: (context, presSnap) {
              double presupuesto = 0.0;
              if (presSnap.hasData && presSnap.data!.exists) {
                presupuesto = (presSnap.data!['monto'] ?? 0).toDouble();
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tarjeta de Presupuesto con Mes Dinámico
                    _buildPresupuestoCard(
                      context,
                      totalGastadoMesActual,
                      presupuesto,
                    ),
                    const SizedBox(height: 25),
                    _buildHeaderSection(
                        context, "Por Categoría", true, onTabSelected),
                    const SizedBox(height: 15),
                    if (gastosPorCategoria.isEmpty)
                      const Center(
                          child: Text("Sin gastos en este mes",
                              style: TextStyle(color: Colors.grey)))
                    else
                      ...gastosPorCategoria.entries.map(
                        (e) => _buildCategoryProgress(
                            e.key, e.value, totalGastadoMesActual),
                      ),
                    const SizedBox(height: 25),
                    _buildHeaderSection(
                        context, "Gastos Recientes", false, onTabSelected),
                    const SizedBox(height: 15),
                    // Lista de gastos filtrada visualmente también
                    _buildRecentList(docs.where((d) {
                      final f = (d['fecha'] as Timestamp?)?.toDate();
                      return f != null &&
                          DateFormat('yyyy-MM').format(f) == _mesActualId;
                    }).toList()),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ================= DISEÑO DE TARJETA ACTUALIZADO =================

  Widget _buildPresupuestoCard(
      BuildContext context, double total, double presupuesto) {
    final double porcentaje =
        presupuesto > 0 ? (total / presupuesto).clamp(0.0, 1.0) : 0.0;
    final double restante = presupuesto - total;
    final int porcentajeTexto = (porcentaje * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E293B), Color(0xFF111827)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "GASTOS DE $_nombreMesActual", // Detecta el mes automáticamente
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "S/ ${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _editarPresupuesto(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.account_balance_wallet,
                      color: Colors.white, size: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Presupuesto mensual",
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
              Text(
                "S/ ${presupuesto.toStringAsFixed(2)}",
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: porcentaje,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("$porcentajeTexto% Utilizado",
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.5), fontSize: 14)),
              Text(
                "Restante: S/ ${restante.toStringAsFixed(2)}",
                style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _editarPresupuesto(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C2331),
        title: Text("Presupuesto para $_nombreMesActual",
            style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Ej: 2500",
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.white24)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text("Cancelar", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () async {
              final monto = double.tryParse(controller.text);
              if (monto == null) return;
              await FirebaseFirestore.instance
                  .collection('presupuestos')
                  .doc(_presupuestoDocId)
                  .set({
                'familiaId': userData['familiaId'],
                'mes': _mesActualId,
                'monto': monto,
              });
              Navigator.pop(context);
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryProgress(
      String titulo, double monto, double totalGlobal) {
    Color color = const Color(0xFF2D8EFF);
    if (titulo == 'Alimentación') color = Colors.orange;
    if (titulo == 'Servicios') color = Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: const Color(0xFF1C2331),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Row(
            children: [
              Text(titulo,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)),
              const Spacer(),
              Text("S/ ${monto.toStringAsFixed(2)}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: totalGlobal > 0 ? monto / totalGlobal : 0,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentList(List<QueryDocumentSnapshot> docs) {
    final recientes = docs.length > 5 ? docs.sublist(0, 5) : docs;
    return Column(
      children: recientes.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
              color: const Color(0xFF1C2331).withOpacity(0.5),
              borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            title: Text(data['descripcion'] ?? 'Gasto',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            subtitle: Text(data['usuarioNombre'] ?? 'Usuario',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: Text("- S/ ${data['monto']}",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHeaderSection(BuildContext context, String title,
      bool showAction, Function(int) onTabSelected) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        if (showAction)
          TextButton(
            onPressed: () => onTabSelected(3),
            child: const Text("Ver todo",
                style: TextStyle(color: Color(0xFF2D8EFF))),
          ),
      ],
    );
  }

  IconData _getIcon(String cat) {
    switch (cat) {
      case 'Alimentación':
        return Icons.restaurant;
      case 'Transporte':
        return Icons.directions_car;
      case 'Hogar':
        return Icons.home;
      case 'Servicios':
        return Icons.flash_on;
      default:
        return Icons.more_horiz;
    }
  }
}
