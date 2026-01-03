import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'stats_screen.dart';
import 'profile_screen.dart';
import 'add_expense_screen.dart';
import 'my_expenses_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const HomeScreen({super.key, required this.userData});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Color(0xFF2D8EFF);
    const Color inactiveColor = Colors.grey;

    final List<Widget> pages = [
      DashboardScreen(
        userData: widget.userData,
        onTabSelected: _onTabSelected,
      ),
      MyExpensesScreen(userData: widget.userData),
      AddExpenseScreen(
        familiaId: widget.userData['familiaId'],
        nombreUsuario: widget.userData['nombre'],
        usuarioId: widget.userData['usuarioId'],
      ),
      StatsScreen(userData: widget.userData),
      ProfileScreen(userData: widget.userData),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: activeColor,
        unselectedItemColor: inactiveColor,
        backgroundColor: const Color(0xFF1C2331),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        // Forzamos que siempre se vean las etiquetas de los otros iconos
        showUnselectedLabels: true,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Mis Gastos',
          ),
          // ✨ BOTÓN DE AÑADIR (Sin texto y con indicador de estado)
          BottomNavigationBarItem(
            icon: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: EdgeInsets.all(_currentIndex == 2 ? 2 : 0),
              child: Icon(
                Icons.add_circle,
                size: _currentIndex == 2
                    ? 52
                    : 48, // Crece ligeramente si está seleccionado
                color: _currentIndex == 2
                    ? activeColor
                    : activeColor.withOpacity(0.7),
              ),
            ),
            label: '', // ❌ Texto vacío para "Añadir"
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_rounded),
            label: 'Stats',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
