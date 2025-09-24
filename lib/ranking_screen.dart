import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Añade esta importación

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? user = FirebaseAuth.instance.currentUser;

  int _selectedIndex = 2;
  final List<String> _routes = ['/home', '/quinielasusuario', '/ranking'];

  Future<Map<String, Map<String, dynamic>>> calcularRanking() async {
    Map<String, Map<String, dynamic>> ranking = {};

    final jornadasSnapshot = await _firestore.collection('quinielas').get();

    for (var jornadaDoc in jornadasSnapshot.docs) {
      final ganadoresSnapshot = await _firestore
          .collection('quinielas')
          .doc(jornadaDoc.id)
          .collection('ganadores')
          .get();

      for (var ganadorDoc in ganadoresSnapshot.docs) {
        final data = ganadorDoc.data();
        final correo = data['correo'] as String?;
        final nombre = data['nombre'] as String?;
        final aciertos = data['aciertos'] as int?;
        final fecha = data['fecha'] as Timestamp?;

        if (correo != null && aciertos != null) {
          if (!ranking.containsKey(correo)) {
            ranking[correo] = {
              'nombre': nombre ?? 'Anónimo',
              'victorias': 0,
              'aciertos_totales': 0,
              'ultima_victoria': fecha,
            };
          }

          // Actualizar estadísticas
          ranking[correo]!['victorias'] = ranking[correo]!['victorias'] + 1;
          ranking[correo]!['aciertos_totales'] =
              ranking[correo]!['aciertos_totales'] + aciertos;

          // Actualizar fecha de última victoria
          if (fecha != null) {
            final fechaActual =
                ranking[correo]!['ultima_victoria'] as Timestamp?;
            if (fechaActual == null || fecha.compareTo(fechaActual) > 0) {
              ranking[correo]!['ultima_victoria'] = fecha;
            }
          }
        }
      }
    }

    return ranking;
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pushReplacementNamed(context, _routes[index]);
  }

  @override
  Widget build(BuildContext context) {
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
                leading: const Icon(Icons.person, color: Color(0xFFB28735)),
                title: const Text(
                  'Perfil de Usuario',
                  style: TextStyle(
                    color: Color(0xFFB28735), // Cambia el color aquí
                  ),
                ),
                onTap: () => Navigator.pushNamed(context, '/profile'),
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
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Map<String, Map<String, dynamic>>>(
          future: calcularRanking(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Error al cargar ranking.'));
            }

            final rankingData = snapshot.data ?? {};
            if (rankingData.isEmpty) {
              return const Center(
                child: Text('No hay ranking disponible aún.'),
              );
            }

            final rankingList = rankingData.entries.toList()
              ..sort((a, b) {
                final cmpVictories = b.value['victorias'].compareTo(
                  a.value['victorias'],
                );
                if (cmpVictories != 0) return cmpVictories;
                return b.value['aciertos_totales'].compareTo(
                  a.value['aciertos_totales'],
                );
              });

            return ListView.builder(
              itemCount: rankingList.length,
              itemBuilder: (context, index) {
                final entry = rankingList[index];
                final correo = entry.key;
                final datos = entry.value;

                return _buildRankingItem(
                  index: index + 1,
                  correo: correo,
                  nombre: datos['nombre'],
                  victorias: datos['victorias'],
                  aciertos: datos['aciertos_totales'],
                  ultimaVictoria: datos['ultima_victoria'],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Color(0xFFB28735),
        backgroundColor: Colors.black, // Cambia esto al color que prefieras
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer),
            label: 'Jornada',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Mis Quinielas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Ranking',
          ),
        ],
      ),
    );
  }

  Widget _buildRankingItem({
    required int index,
    required String correo,
    required String nombre,
    required int victorias,
    required int aciertos,
    required Timestamp? ultimaVictoria,
  }) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 10),
      color: Color.fromARGB(255, 0, 0, 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFB28735), width: 2),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        leading: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.black,
              child: Text(
                '$index',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB28735),
                ),
              ),
            ),
            if (index == 1)
              CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFB28735),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            if (index == 2)
              CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFC0C0C0),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            if (index == 3)
              CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFCD7F32),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          nombre,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFFB28735),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ultimaVictoria != null)
              Text(
                'Última victoria: ${DateFormat('dd/MM/yyyy').format(ultimaVictoria.toDate())}',
                style: const TextStyle(fontSize: 12, color: Color(0xFFB28735)),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$victorias Win',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB28735),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
