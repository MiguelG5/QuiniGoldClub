import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QuinielasUsuarioScreen extends StatefulWidget {
  const QuinielasUsuarioScreen({super.key});

  @override
  State<QuinielasUsuarioScreen> createState() => _QuinielasUsuarioScreenState();
}

class _QuinielasUsuarioScreenState extends State<QuinielasUsuarioScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? user = FirebaseAuth.instance.currentUser;

  String? jornadaSeleccionada;
  List<String> jornadasDisponibles = [];
  List<dynamic> partidosDeLaJornada = [];
  List<String> resultadosDeLaJornada = [];

  int _selectedIndex = 1;
  final List<String> _routes = ['/home', '/quinielasusuario', '/ranking'];

  @override
  void initState() {
    super.initState();
    _cargarJornadas();
  }

  Future<void> _cargarJornadas() async {
    final uid = user?.uid;
    if (uid == null) return;

    final submissionsSnapshot = await _firestore
        .collectionGroup('submissions')
        .where('usuario_id', isEqualTo: uid)
        .get();

    final jornadasDelUsuario = submissionsSnapshot.docs
        .map((doc) => doc.reference.parent.parent?.id)
        .whereType<String>()
        .toSet();

    final configDoc =
        await _firestore.collection('config').doc('jornada_activa').get();
    final jornadaActiva = configDoc.data()?['jornada'];

    // Aseguramos que la activa esté incluida
    if (jornadaActiva != null) {
      jornadasDelUsuario.add(jornadaActiva);

      // Cargar los partidos y resultados de la activa
      if (jornadaSeleccionada == null) {
        final jornadaDoc =
            await _firestore.collection('quinielas').doc(jornadaActiva).get();
        partidosDeLaJornada = jornadaDoc.data()?['partidos'] ?? [];
        resultadosDeLaJornada = List<String>.from(
          (jornadaDoc.data()?['resultados'] ?? []).map((e) => e ?? 'Pendiente'),
        );
      }
    }

    setState(() {
      jornadasDisponibles = jornadasDelUsuario.toList();
      jornadaSeleccionada ??= jornadaActiva;
    });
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
    if (jornadaSeleccionada == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 250),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Color.fromARGB(255, 0, 0, 0)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: jornadaSeleccionada,
                  icon: const Icon(Icons.arrow_drop_down,
                      color: Color(0xFFB28735)),
                  isExpanded: true,
                  underline: const SizedBox(),
                  dropdownColor: Colors.black,
                  style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFFB28735),
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (String? nuevaJornada) async {
                    final jornadaDoc = await _firestore
                        .collection('quinielas')
                        .doc(nuevaJornada!)
                        .get();
                    final nuevosPartidos = jornadaDoc.data()?['partidos'] ?? [];
                    final nuevosResultados = List<String>.from(
                      (jornadaDoc.data()?['resultados'] ?? [])
                          .map((e) => e ?? 'Pendiente'),
                    );

                    setState(() {
                      jornadaSeleccionada = nuevaJornada;
                      partidosDeLaJornada = nuevosPartidos;
                      resultadosDeLaJornada = nuevosResultados;
                    });
                  },
                  selectedItemBuilder: (BuildContext context) {
                    return jornadasDisponibles.map((jornada) {
                      return Center(
                        child: Text(
                          jornada.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 17,
                            color: Color(0xFFB28735),
                          ),
                        ),
                      );
                    }).toList();
                  },
                  items: jornadasDisponibles.map((jornada) {
                    return DropdownMenuItem<String>(
                      value: jornada,
                      child: Center(
                        child: Text(
                          jornada.toUpperCase(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Expanded(child: _buildQuinielasList()),
          ],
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

  String _nombreEquipoSeleccionado(String respuesta, int index) {
    if (index >= partidosDeLaJornada.length) return '-';

    final partido = partidosDeLaJornada[index];

    switch (respuesta) {
      case 'Local':
        return partido['local'] ?? 'Local';
      case 'Visitante':
        return partido['visitante'] ?? 'Visitante';
      case 'Empate':
        return 'Empate';
      default:
        return '-';
    }
  }

  Widget _buildQuinielasList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('quinielas')
          .doc(jornadaSeleccionada)
          .collection('submissions')
          .where('usuario_id', isEqualTo: user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Center(
            child: Text(
              'No has metido quiniela en esta $jornadaSeleccionada.',
              style: TextStyle(fontSize: 16, color: Color(0xFFB28735)),
            ),
          );
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final respuestas = List<String>.from(data['respuestas'] ?? []);
            final timestamp = data['timestamp'] as Timestamp?;
            final aciertos = data['aciertos'] as int?;
            final esGanador = data['esGanador'] ?? false;
            final estatus = data['estatus'] ?? 'desconocido';

            return Card(
              elevation: 5,
              color: Colors.black,
              margin: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: esGanador ? Color(0xFFB28735) : Color(0xFFB28735),
                  width: 2,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                title: Text(
                  esGanador
                      ? '🤑🎉 ¡QUINIELA GANADORA! 🏆🤑'
                      : '¡Quiniela enviada con éxito! ⚽🔥',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: esGanador ? Color(0xFFB28735) : Color(0xFFB28735),
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    if (timestamp != null)
                      Text(
                        '📅 ${DateFormat('dd/MM/yyyy - HH:mm').format(timestamp.toDate().toLocal())}',
                        style: const TextStyle(
                            fontSize: 14, color: Color(0xFFB28735)),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '✅ Aciertos: ${aciertos ?? 'Pendiente'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: aciertos != null
                            ? Color(0xFFB28735)
                            : Color(0xFFB28735),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '📌 Estatus: ${estatus.toString().toUpperCase()}',
                      style: TextStyle(
                        fontSize: 14,
                        color: estatus == 'pendiente'
                            ? Color(0xFFB28735)
                            : (estatus == 'pagado'
                                ? Color(0xFFB28735)
                                : const Color.fromARGB(255, 255, 0, 0)),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(
                        color:
                            esGanador ? Color(0xFFB28735) : Color(0xFFB28735)),
                    const SizedBox(height: 8),
                    _buildResultadosPreview(
                      respuestas,
                      partidosDeLaJornada,
                      resultadosDeLaJornada,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResultadosPreview(
    List<String> respuestas,
    List<dynamic> partidos,
    List<String> resultados,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(respuestas.length, (i) {
        final respuestaUsuario = respuestas[i];
        final resultadoReal = resultados.length > i ? resultados[i] : null;
        final partido = partidos.length > i ? partidos[i] : null;

        final nombrePartido = partido != null
            ? "${partido['local']} vs ${partido['visitante']}"
            : 'Partido desconocido';

        String equipoSeleccionado;
        String equipoResultado;

        if (partido != null) {
          equipoSeleccionado = _nombreEquipoSeleccionado(respuestaUsuario, i);
          equipoResultado =
              resultadoReal != null && resultadoReal != 'Pendiente'
                  ? _nombreEquipoSeleccionado(resultadoReal, i)
                  : 'Pendiente';
        } else {
          equipoSeleccionado = respuestaUsuario;
          equipoResultado = resultadoReal ?? 'Pendiente';
        }

        Color color;
        IconData icono;

        if (resultadoReal == null || resultadoReal == 'Pendiente') {
          color = const Color(0xFFB28735);
          icono = Icons.help_outline;
        } else if (respuestaUsuario == resultadoReal) {
          color = Colors.green;
          icono = Icons.check_circle_outline;
        } else {
          color = Colors.red;
          icono = Icons.cancel_outlined;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8.0),
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            children: [
              Icon(icono, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "$nombrePartido\nSeleccionaste: $equipoSeleccionado${resultadoReal == null || resultadoReal == 'Pendiente' ? '' : " | Resultado: $equipoResultado"}",
                  style: TextStyle(color: color, fontSize: 14),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
