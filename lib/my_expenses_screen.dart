import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MyExpensesScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const MyExpensesScreen({super.key, required this.userData});

  @override
  State<MyExpensesScreen> createState() => _MyExpensesScreenState();
}

class _MyExpensesScreenState extends State<MyExpensesScreen> {
  // 🔹 CAMBIO: Iniciamos con la fecha de hoy por defecto
  DateTime? _selectedDate = DateTime.now();

  static const Color bgColor = Color(0xFF0D1217);
  static const Color cardColor = Color(0xFF1A222A);
  static const Color accentBlue = Color(0xFF2D8EFF);

  @override
  Widget build(BuildContext context) {
    final String usuarioId = widget.userData['usuarioId'] ?? "";
    final String familiaId = widget.userData['familiaId'] ?? "";
    final String usuarioNombre = widget.userData['nombre'] ?? "Usuario";

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Mis Gastos", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
          ),
          // 🔹 CAMBIO: El botón cerrar ahora resetea al día de hoy
          if (_selectedDate != null && !DateUtils.isSameDay(_selectedDate, DateTime.now()))
            IconButton(
              icon: const Icon(Icons.today),
              tooltip: "Volver a hoy",
              onPressed: () => setState(() => _selectedDate = DateTime.now()),
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('gastos')
            .where('usuarioId', isEqualTo: usuarioId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: accentBlue));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No tienes gastos registrados", style: TextStyle(color: Colors.grey)));
          }

          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['fecha'] == null) return false;
            
            final DateTime fechaGasto = (data['fecha'] as Timestamp).toDate();

            // Si por alguna razón _selectedDate es nulo, mostrar todo (opcional)
            if (_selectedDate == null) return true;

            // 🔹 Comparación exacta por día (ignora horas)
            return fechaGasto.year == _selectedDate!.year &&
                   fechaGasto.month == _selectedDate!.month &&
                   fechaGasto.day == _selectedDate!.day;
          }).toList()
            ..sort((a, b) {
              final fa = (a['fecha'] as Timestamp).toDate();
              final fb = (b['fecha'] as Timestamp).toDate();
              return fb.compareTo(fa); 
            });

          final double totalDia = docs.fold(0.0, (acc, doc) => acc + ((doc['monto'] as num?)?.toDouble() ?? 0.0));

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDate == null ? "Total acumulado" : "Total del día",
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      Text(
                        "S/ ${totalDia.toStringAsFixed(2)}",
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              
              Expanded(
                child: docs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.receipt_long, color: Colors.grey, size: 50),
                            const SizedBox(height: 10),
                            Text(
                              "No hay gastos para el ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}", 
                              style: const TextStyle(color: Colors.grey)
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final fecha = (data['fecha'] as Timestamp).toDate();

                          return Dismissible(
                            key: Key(doc.id),
                            direction: DismissDirection.endToStart,
                            background: _buildDeleteBackground(),
                            confirmDismiss: (dir) => _confirmDelete(context),
                            onDismissed: (dir) => FirebaseFirestore.instance.collection('gastos').doc(doc.id).delete(),
                            child: GestureDetector(
                              onTap: () => _showExpenseForm(context, usuarioId, familiaId, usuarioNombre, doc: doc),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: accentBlue.withOpacity(0.1),
                                      child: Icon(_getIcon(data['categoria']), color: accentBlue, size: 20),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(data['descripcion'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                          Text(DateFormat('hh:mm a').format(fecha), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    Text("S/ ${data['monto']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: accentBlue,
              onPrimary: Colors.white,
              surface: cardColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _showExpenseForm(BuildContext context, String uId, String fId, String uNombre, {DocumentSnapshot? doc}) {
    final isEditing = doc != null;
    if (!isEditing) return;

    final descCtrl = TextEditingController(text: doc['descripcion'] ?? "");
    final montoCtrl = TextEditingController(text: doc['monto'].toString());
    String cat = doc['categoria'] ?? "Alimentación";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Editar Gasto", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: descCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Descripción", labelStyle: TextStyle(color: Colors.grey))),
            TextField(controller: montoCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Monto S/", labelStyle: TextStyle(color: Colors.grey))),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: cat,
              dropdownColor: cardColor,
              style: const TextStyle(color: Colors.white),
              items: ['Alimentación', 'Transporte', 'Ocio', 'Hogar'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => cat = v!,
              decoration: const InputDecoration(labelText: "Categoría", labelStyle: TextStyle(color: Colors.grey)),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: accentBlue),
                onPressed: () async {
                  await FirebaseFirestore.instance.collection('gastos').doc(doc.id).update({
                    'descripcion': descCtrl.text,
                    'monto': double.tryParse(montoCtrl.text) ?? 0,
                    'categoria': cat,
                  });
                  Navigator.pop(context);
                },
                child: const Text("Actualizar"),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(16)),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text("Eliminar", style: TextStyle(color: Colors.white)),
        content: const Text("¿Estás seguro?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("NO")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("SÍ", style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }

  IconData _getIcon(String? cat) {
    switch (cat) {
      case 'Alimentación': return Icons.restaurant;
      case 'Transporte': return Icons.directions_car;
      case 'Ocio': return Icons.videogame_asset;
      case 'Hogar': return Icons.home;
      default: return Icons.receipt;
    }
  }
}