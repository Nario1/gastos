import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

class StatsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const StatsScreen({super.key, required this.userData});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isHighContrast = false;
  double _fontSizeMultiplier = 1.0;
  DateTime _fechaVisualizada = DateTime.now();

  String get _mesId => DateFormat('yyyy-MM').format(_fechaVisualizada);
  String get _nombreMes =>
      DateFormat('MMMM yyyy', 'es').format(_fechaVisualizada).toUpperCase();

  final List<Color> listaColores = [
    const Color(0xFF00E676),
    const Color(0xFFA259FF),
    const Color(0xFF42A5F5),
    const Color(0xFFFFB74D),
    const Color(0xFFEF5350),
    const Color(0xFF00BEC5),
    const Color(0xFFEC407A),
    const Color(0xFF9CCC65),
    const Color(0xFF7986CB),
    const Color(0xFFFF7043),
    const Color(0xFFE91E63),
    const Color(0xFF26A69A),
    const Color(0xFF5C6BC0),
    const Color(0xFFFFCA28),
    const Color(0xFF8D6E63),
    const Color(0xFF78909C),
    const Color(0xFFD4E157),
    const Color(0xFFAB47BC),
    const Color(0xFF26C6DA),
    const Color(0xFFFFA726),
  ];

  static const Color bgColor = Color(0xFF0B1014);
  static const Color cardColor = Color(0xFF141A1F);

  Color _obtenerColor(int index) {
    if (index < listaColores.length) return listaColores[index];
    return Colors.primaries[index % Colors.primaries.length];
  }

  void _seleccionarMesAnio() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => Container(
        height: 300,
        color: const Color(0xFF1C2331),
        child: Column(
          children: [
            Container(
              color: const Color(0xFF141A1F),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancelar',
                        style: TextStyle(color: Colors.grey)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  CupertinoButton(
                    child: const Text('Aceptar',
                        style: TextStyle(
                            color: Color(0xFF2D8EFF),
                            fontWeight: FontWeight.bold)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.monthYear,
                initialDateTime: _fechaVisualizada,
                onDateTimeChanged: (DateTime newDate) {
                  setState(() => _fechaVisualizada = newDate);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetalleCategoria(
      String categoria, List<QueryDocumentSnapshot> todosLosGastos) {
    final gastosFiltrados = todosLosGastos.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['categoria'] == categoria;
    }).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Text("Detalle de Gastos",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(_nombreMes,
                  style: const TextStyle(color: Colors.grey, fontSize: 14)),
              const Divider(color: Colors.white10, height: 30),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: gastosFiltrados.length,
                  itemBuilder: (context, index) {
                    final data =
                        gastosFiltrados[index].data() as Map<String, dynamic>;
                    final DateTime fecha =
                        (data['fecha'] as Timestamp).toDate();
                    final String quienGasto =
                        data['usuarioNombre'] ?? "Desconocido";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // CATEGORÍA ARRIBA
                              Text(
                                data['categoria']?.toString().toUpperCase() ??
                                    "SIN CATEGORÍA",
                                style: const TextStyle(
                                    color: Color(0xFF2D8EFF),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    letterSpacing: 1.1),
                              ),
                              Text(
                                "S/ ${data['monto'].toStringAsFixed(2)}",
                                style: const TextStyle(
                                    color: Color(0xFFEF5350),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // DESCRIPCIÓN DEBAJO DE CATEGORÍA
                          Text(
                            data['descripcion'] ?? "Sin descripción",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.person_outline,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 5),
                              Text("Por: $quienGasto",
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.access_time,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 5),
                              Text(
                                DateFormat('dd/MM/yyyy - hh:mm a')
                                    .format(fecha),
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color currentBg = _isHighContrast ? Colors.black : bgColor;
    final Color textColor =
        _isHighContrast ? Colors.yellowAccent : Colors.white;

    return Scaffold(
      backgroundColor: currentBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Estadísticas",
            style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 18 * _fontSizeMultiplier)),
        backgroundColor: currentBg,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (DateFormat('yyyy-MM').format(_fechaVisualizada) !=
              DateFormat('yyyy-MM').format(DateTime.now()))
            CupertinoButton(
              padding: EdgeInsets.zero,
              child:
                  const Text("Hoy", style: TextStyle(color: Color(0xFF00E676))),
              onPressed: () =>
                  setState(() => _fechaVisualizada = DateTime.now()),
            ),
          IconButton(
            icon: const Icon(CupertinoIcons.calendar, color: Color(0xFF2D8EFF)),
            onPressed: _seleccionarMesAnio,
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('presupuestos')
            .doc('${widget.userData['familiaId']}_$_mesId')
            .snapshots(),
        builder: (context, presuSnapshot) {
          double presupuestoConfigurado = 0.0;
          if (presuSnapshot.hasData && presuSnapshot.data!.exists) {
            presupuestoConfigurado =
                (presuSnapshot.data!['monto'] as num).toDouble();
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('gastos')
                .where('familiaId', isEqualTo: widget.userData['familiaId'])
                .snapshots(),
            builder: (context, gastosSnapshot) {
              if (gastosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2D8EFF)));
              }

              double totalGastado = 0;
              Map<String, double> catTotals = {};
              double maxMonto = 0;
              String tituloMaxGasto = "N/A";
              List<QueryDocumentSnapshot> docsDelMes = [];

              if (gastosSnapshot.hasData) {
                for (var doc in gastosSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final timestamp = data['fecha'] as Timestamp?;

                  if (timestamp != null) {
                    DateTime fechaGasto = timestamp.toDate();
                    if (DateFormat('yyyy-MM').format(fechaGasto) == _mesId) {
                      docsDelMes.add(doc);
                      final double monto = (data['monto'] as num).toDouble();
                      final String cat = data['categoria'] ?? 'Otros';
                      totalGastado += monto;
                      catTotals[cat] = (catTotals[cat] ?? 0) + monto;
                      if (monto > maxMonto) {
                        maxMonto = monto;
                        tituloMaxGasto = data['descripcion'] ?? cat;
                      }
                    }
                  }
                }
              }

              int diasEnMes = DateTime(
                      _fechaVisualizada.year, _fechaVisualizada.month + 1, 0)
                  .day;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainBudgetCard(
                        totalGastado, presupuestoConfigurado, textColor),
                    const SizedBox(height: 20),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          _buildSmallInfoCard(
                              "Promedio Diario",
                              "S/ ${(totalGastado / diasEnMes).toStringAsFixed(2)}",
                              CupertinoIcons.calendar,
                              const Color(0xFF42A5F5),
                              textColor),
                          const SizedBox(width: 15),
                          _buildSmallInfoCard(
                              "Gasto más alto",
                              "S/ ${maxMonto.toStringAsFixed(2)}",
                              CupertinoIcons.exclamationmark_triangle,
                              const Color(0xFFFFB74D),
                              textColor,
                              sub: tituloMaxGasto),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildDonutChart(catTotals, totalGastado, textColor),
                    const SizedBox(height: 30),
                    ...catTotals.entries.indexed.map((entry) {
                      int idx = entry.$1;
                      var e = entry.$2;
                      return GestureDetector(
                        onTap: () =>
                            _mostrarDetalleCategoria(e.key, docsDelMes),
                        child: _buildCategoryTile(e.key, e.value, totalGastado,
                            textColor, _obtenerColor(idx)),
                      );
                    }).toList(),
                    const SizedBox(height: 30),
                    _buildAccessibilitySettings(textColor),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMainBudgetCard(
      double total, double presupuesto, Color textColor) {
    double porcentaje =
        presupuesto > 0 ? (total / presupuesto).clamp(0.0, 1.0) : 0.0;
    double restante = presupuesto - total;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF111827)]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("GASTOS DE $_nombreMes",
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const Icon(CupertinoIcons.creditcard,
                  color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text("S/ ${total.toStringAsFixed(2)}",
              style: TextStyle(
                  color: textColor, fontSize: 38, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Presupuesto mensual",
                  style: TextStyle(color: Colors.white70, fontSize: 15)),
              Text("S/ ${presupuesto.toStringAsFixed(2)}",
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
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
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${(porcentaje * 100).toInt()}% Utilizado",
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.5), fontSize: 13)),
              Text("Restante: S/ ${restante.toStringAsFixed(2)}",
                  style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSmallInfoCard(
      String title, String val, IconData icon, Color iconCol, Color textColor,
      {String? sub}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: cardColor, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Text(title,
                        style: TextStyle(
                            color: textColor.withOpacity(0.5),
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)),
                Icon(icon, color: iconCol, size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Text(val,
                style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5)),
            if (sub != null) ...[
              const SizedBox(height: 4),
              Text(sub,
                  style: TextStyle(
                      color: textColor.withOpacity(0.4),
                      fontSize: 10,
                      overflow: TextOverflow.ellipsis),
                  maxLines: 1),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDonutChart(
      Map<String, double> data, double total, Color textColor) {
    String topCat = "N/A";
    double topMonto = 0;
    data.forEach((key, value) {
      if (value > topMonto) {
        topMonto = value;
        topCat = key;
      }
    });
    double porcTop = total > 0 ? (topMonto / total) * 100 : 0;
    int colorIdx = 0;
    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(PieChartData(
              sectionsSpace: 5,
              centerSpaceRadius: 70,
              sections: data.entries.map((e) {
                final color = _obtenerColor(colorIdx);
                colorIdx++;
                return PieChartSectionData(
                    color: color, value: e.value, radius: 22, showTitle: false);
              }).toList())),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text("Top: $topCat",
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text("${porcTop.toInt()}%",
                style: TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),
          ]),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String name, double amount, double total,
      Color textColor, Color catColor) {
    int percent = total > 0 ? ((amount / total) * 100).toInt() : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: catColor, shape: BoxShape.circle)),
        const SizedBox(width: 15),
        Expanded(
            child: Text(name,
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500))),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text("S/ ${amount.toStringAsFixed(2)}",
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          Text("$percent%",
              style:
                  TextStyle(color: textColor.withOpacity(0.4), fontSize: 12)),
        ])
      ]),
    );
  }

  Widget _buildAccessibilitySettings(Color textColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: cardColor, borderRadius: BorderRadius.circular(20)),
      child: SwitchListTile(
        title: Text("Alto Contraste", style: TextStyle(color: textColor)),
        value: _isHighContrast,
        onChanged: (v) => setState(() => _isHighContrast = v),
      ),
    );
  }
}
