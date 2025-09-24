import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? user = FirebaseAuth.instance.currentUser;
  String formattedDate = '';

  @override
  void initState() {
    super.initState();
    _initDate();
  }

  Future<void> _initDate() async {
    await initializeDateFormatting('es', null);
    final creationTime = user?.metadata.creationTime;
    if (creationTime != null) {
      setState(() {
        formattedDate = DateFormat('dd MMMM yyyy', 'es').format(creationTime);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("No hay usuario autenticado.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: GestureDetector(
          onTap: () {
            Navigator.pushNamed(
                context, '/home'); // O usa pushReplacementNamed si prefieres
          },
          child: SizedBox(
            height: 50, // Ajusta esto según el tamaño de tu logo
            child: Image.asset('assets/LogoSinEslogan.png'),
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFFB28735)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          StreamBuilder<DocumentSnapshot>(
            stream:
                _firestore.collection('usuarios').doc(user?.uid).snapshots(),
            builder: (context, snapshot) {
              return Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: user?.photoURL != null
                          ? NetworkImage(user!.photoURL!)
                          : const AssetImage('assets/avatar_placeholder.png')
                              as ImageProvider,
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: const Color.fromARGB(255, 0, 0,
              0), // Cambia esto al color que quieras, por ejemplo Colors.green[50]
          child: Column(
            children: [
              const SizedBox(height: 40),
              ListTile(
                leading: const Icon(Icons.home, color: Color(0xFFB28735)),
                title: const Text(
                  'Inicio',
                  style: TextStyle(
                    color: Color(0xFFB28735), // Cambia el color aquí
                  ),
                ),
                onTap: () => Navigator.pushNamed(context, '/home'),
              ),
              const Spacer(),
              const Divider(color: Color(0xFFB28735)),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFB28735)),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(
                    color: Color(0xFFB28735), // Cambia el color aquí
                  ),
                ),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Perfil de usuario',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Color(0xFFB28735)),
            ),
            const SizedBox(height: 30),
            CircleAvatar(
              radius: 60,
              backgroundImage: user!.photoURL != null
                  ? NetworkImage(user!.photoURL!)
                  : const AssetImage('assets/avatar_placeholder.png')
                      as ImageProvider,
            ),
            const SizedBox(height: 20),
            Text(
              user!.displayName != null
                  ? '👤 ${user!.displayName}'
                  : '👤 Nombre no disponible',
              style: const TextStyle(fontSize: 20, color: Color(0xFFB28735)),
            ),
            const SizedBox(height: 10),
            Text(
              '📧 ${user!.email ?? 'Correo no disponible'}',
              style: const TextStyle(fontSize: 18, color: Color(0xFFB28735)),
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFFB28735)),
            Text(
              formattedDate.isNotEmpty
                  ? '📅 Miembro desde: $formattedDate'
                  : '⏳ Cargando fecha...',
              style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFB28735)),
            ),
          ],
        ),
      ),
    );
  }
}
