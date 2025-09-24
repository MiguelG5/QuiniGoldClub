import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuinielasParticipantesScreen extends StatefulWidget {
  const QuinielasParticipantesScreen({super.key});

  @override
  State<QuinielasParticipantesScreen> createState() =>
      _QuinielasParticipantesScreenState();
}

class _QuinielasParticipantesScreenState
    extends State<QuinielasParticipantesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? user = FirebaseAuth.instance.currentUser;

  String? jornadaSeleccionada;
  List<String> jornadasDisponibles = [];
  List<dynamic> partidosDeLaJornada = [];
  List<String> resultadosDeLaJornada = [];

  @override
  void initState() {
    super.initState();
    _cargarJornadas();
  }

  Future<void> _cargarJornadas() async {
    final configDoc =
        await _firestore.collection('config').doc('jornada_activa').get();
    final activa = configDoc.data()?['jornada'];

    if (activa != null) {
      final jornadaDoc =
          await _firestore.collection('quinielas').doc(activa).get();
      partidosDeLaJornada = jornadaDoc.data()?['partidos'] ?? [];
      resultadosDeLaJornada = List<String>.from(
        (jornadaDoc.data()?['resultados'] ?? []).map((e) => e ?? 'Pendiente'),
      );
    }

    setState(() {
      jornadaSeleccionada = activa;
    });
  }

  Future<List<Map<String, dynamic>>> _cargarQuinielas() async {
    final snapshot = await _firestore
        .collection('quinielas')
        .doc(jornadaSeleccionada)
        .collection('submissions')
        .get();

    List<Map<String, dynamic>> quinielas = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final nombre = data['nombre'] ?? 'Anónimo';
      final respuestas = List<String>.from(data['respuestas'] ?? []);
      final aciertos = data['aciertos'] ?? 0;

      quinielas.add({
        'nombre': nombre,
        'respuestas': respuestas,
        'aciertos': aciertos,
      });
    }

    // 🔥 Ordenar de mayor a menor según aciertos
    quinielas
        .sort((a, b) => (b['aciertos'] as int).compareTo(a['aciertos'] as int));

    return quinielas;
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

  Color _colorRespuesta(String respuesta, int index) {
    if (resultadosDeLaJornada.length > index) {
      final resultado = resultadosDeLaJornada[index];
      if (resultado == 'Pendiente') return Colors.grey;
      return respuesta == resultado ? Colors.green : Colors.red;
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/home'),
          child: SizedBox(
            height: 50,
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
          color: const Color.fromARGB(255, 0, 0, 0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              ListTile(
                leading: const Icon(Icons.home, color: Color(0xFFB28735)),
                title: const Text(
                  'Inicio',
                  style: TextStyle(color: Color(0xFFB28735)),
                ),
                onTap: () => Navigator.pushNamed(context, '/home'),
              ),
              const Spacer(),
              const Divider(color: Color(0xFFB28735)),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFB28735)),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: Color(0xFFB28735)),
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
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              jornadaSeleccionada?.toUpperCase() ?? 'Cargando...',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB28735),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: jornadaSeleccionada == null
                  ? const Center(child: CircularProgressIndicator())
                  : FutureBuilder<List<Map<String, dynamic>>>(
                      future: _cargarQuinielas(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final quinielas = snapshot.data ?? [];

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateColor.resolveWith(
                                (states) => Colors.black),
                            columns: [
                              const DataColumn(
                                  label: Text('Nombre',
                                      style:
                                          TextStyle(color: Color(0xFFB28735)))),
                              for (int i = 0;
                                  i < partidosDeLaJornada.length;
                                  i++)
                                DataColumn(
                                  label: Text(
                                    '${partidosDeLaJornada[i]['local']} vs ${partidosDeLaJornada[i]['visitante']}',
                                    style: const TextStyle(
                                      color: Color(0xFFB28735),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              const DataColumn(
                                  label: Text('Aciertos',
                                      style:
                                          TextStyle(color: Color(0xFFB28735)))),
                            ],
                            rows: quinielas.map((quiniela) {
                              final respuestas =
                                  quiniela['respuestas'] as List<String>;
                              return DataRow(cells: [
                                DataCell(Text(quiniela['nombre'],
                                    style: const TextStyle(
                                        color: Color(0xFFB28735)))),
                                for (int i = 0;
                                    i < partidosDeLaJornada.length;
                                    i++)
                                  DataCell(Text(
                                    _nombreEquipoSeleccionado(
                                      respuestas.length > i
                                          ? respuestas[i]
                                          : '-',
                                      i,
                                    ),
                                    style: TextStyle(
                                      color: _colorRespuesta(
                                        respuestas.length > i
                                            ? respuestas[i]
                                            : '-',
                                        i,
                                      ),
                                    ),
                                  )),
                                DataCell(Text('${quiniela['aciertos']}',
                                    style: const TextStyle(
                                        color: Color(0xFFB28735))))
                              ]);
                            }).toList(),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
