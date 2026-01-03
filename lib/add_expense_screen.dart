import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends StatefulWidget {
  final String familiaId;
  final String nombreUsuario;
  final String usuarioId;

  const AddExpenseScreen({
    super.key,
    required this.familiaId,
    required this.nombreUsuario,
    required this.usuarioId,
  });

  @override
  _AddExpenseScreenState createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();
  final _categoriaPersonalizadaController = TextEditingController();

  String _categoriaSeleccionada = 'Alimentación';
  DateTime _fechaSeleccionada = DateTime.now();

  final List<Map<String, dynamic>> _categorias = [
    {'nombre': 'Alimentación', 'icon': Icons.restaurant},
    {'nombre': 'Transporte', 'icon': Icons.directions_car},
    {'nombre': 'Ocio', 'icon': Icons.videogame_asset},
    {'nombre': 'Hogar', 'icon': Icons.home},
    {'nombre': 'Otros', 'icon': Icons.more_horiz},
  ];

  void _guardarGasto() async {
    if (_montoController.text.isEmpty) return;

    String categoriaFinal = _categoriaSeleccionada == 'Otros' &&
            _categoriaPersonalizadaController.text.isNotEmpty
        ? _categoriaPersonalizadaController.text
        : _categoriaSeleccionada;

    try {
      // 1. Guardar en Firebase
      await FirebaseFirestore.instance.collection('gastos').add({
        'monto': double.parse(_montoController.text),
        'descripcion': _notaController.text.isEmpty
            ? categoriaFinal
            : _notaController.text,
        'categoria': categoriaFinal,
        'familiaId': widget.familiaId,
        'usuarioId': widget.usuarioId,
        'usuarioNombre': widget.nombreUsuario,
        'fecha': Timestamp.fromDate(_fechaSeleccionada),
      });

      // 2. RESETEO TOTAL DE LA INTERFAZ
      setState(() {
        _montoController.clear();
        _notaController.clear();
        _categoriaPersonalizadaController.clear();
        _categoriaSeleccionada = 'Alimentación';
        _fechaSeleccionada = DateTime.now(); // ✅ Vuelve a la fecha actual
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gasto guardado correctamente"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Error al guardar: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF2D8EFF),
              onPrimary: Colors.white,
              surface: Color(0xFF1C2331),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Nuevo Gasto",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text(
            "MONTO",
            style: TextStyle(color: Colors.grey, letterSpacing: 1.2),
          ),
          TextField(
            controller: _montoController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 50,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: "0.00",
              hintStyle: TextStyle(color: Colors.white24),
              prefixText: "S/ ",
              prefixStyle: TextStyle(fontSize: 25, color: Colors.grey),
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1C2331),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Categoría",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _categorias
                          .map((cat) => _buildCategoryItem(cat))
                          .toList(),
                    ),
                    if (_categoriaSeleccionada == 'Otros') ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121826),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: TextField(
                          controller: _categoriaPersonalizadaController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: "Escribe tu categoría",
                            border: InputBorder.none,
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    // BOTÓN DE FECHA
                    GestureDetector(
                      onTap: _seleccionarFecha,
                      child: _buildInfoTile(
                        Icons.calendar_today,
                        "Fecha",
                        DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // CAMPO DE NOTA
                    _buildNoteInput(),
                    const SizedBox(height: 40),
                    // BOTÓN GUARDAR
                    ElevatedButton(
                      onPressed: _guardarGasto,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2D8EFF),
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        "✓ Guardar Gasto",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> cat) {
    bool isSelected = _categoriaSeleccionada == cat['nombre'];
    return GestureDetector(
      onTap: () => setState(() => _categoriaSeleccionada = cat['nombre']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D8EFF) : const Color(0xFF121826),
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: Colors.white24) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              cat['icon'],
              size: 18,
              color: isSelected ? Colors.white : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              cat['nombre'],
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121826),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2D8EFF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF2D8EFF)),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 15)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildNoteInput() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF121826),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.description, color: Colors.grey),
          const SizedBox(width: 15),
          Expanded(
            child: TextField(
              controller: _notaController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Nota opcional...",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
