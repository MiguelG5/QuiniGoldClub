import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_custom_tabs/flutter_custom_tabs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<String?> quinielaSeleccionada = [];

  // Tu link directo de Stripe (Checkout pre-creado)
  static const stripeCheckoutUrl =
      'https://buy.stripe.com/6oU14n6VJ0IafNa7uA8ww00';

  bool yaMetoQuiniela = false;
  String jornadaActiva = '';
  bool quinielaBloqueada = false;
  bool isLoading = false;
  Timestamp? fechaBloqueo;
  int _selectedIndex = 0;
  String? nombreGanador;

  final List<String> _routes = ['/home', '/quinielasusuario', '/ranking'];

  @override
  void initState() {
    super.initState();
    _cargarJornadaActiva();
  }

  Future<void> _cargarJornadaActiva() async {
    final doc =
        await _firestore.collection('config').doc('jornada_activa').get();
    final data = doc.data();

    if (data != null && data['jornada'] != null) {
      final jornada = data['jornada'];

      final jornadaDoc =
          await _firestore.collection('quinielas').doc(jornada).get();
      final jornadaData = jornadaDoc.data();

      // Cargar partidos
      final partidosSnapshot = await _firestore
          .collection('quinielas')
          .doc(jornada)
          .collection('partidos')
          .get();

      final totalPartidos = partidosSnapshot.docs.length;

      // Verificar si ya metió quiniela
      final query = await _firestore
          .collection('quinielas')
          .doc(jornada)
          .collection('submissions')
          .where('usuario_id', isEqualTo: user?.uid)
          .limit(1)
          .get();

      final yaTiene = query.docs.isNotEmpty;

      // Consultar ganador
      final ganadoresSnapshot = await _firestore
          .collection('quinielas')
          .doc(jornada)
          .collection('ganadores')
          .limit(1)
          .get();

      String? nombreGanadorTemporal;
      if (ganadoresSnapshot.docs.isNotEmpty) {
        final ganadorData = ganadoresSnapshot.docs.first.data();
        nombreGanadorTemporal = ganadorData['nombre'] ?? 'Sin nombre';
      }

      setState(() {
        jornadaActiva = jornada;
        quinielaBloqueada = jornadaData?['quiniela_bloqueada'] ?? false;
        fechaBloqueo = jornadaData?['fecha_bloqueo'];
        nombreGanador = nombreGanadorTemporal;
        yaMetoQuiniela = yaTiene;
        quinielaSeleccionada =
            List<String?>.filled(totalPartidos, null); // ← aquí el cambio
      });
    }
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
    final isAdmin = user?.email == 'mikeyjaime99@gmail.com';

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
      body: isAdmin ? _adminShortView() : _userView(),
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

  Widget _adminShortView() {
    if (jornadaActiva.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '⚠️ No hay jornada activa seleccionada.',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/admin_upload'),
                icon: const Icon(Icons.upload_file, color: Colors.white),
                label: const Text(
                  'Subir Partidos de la Jornada',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/resultados'),
                icon: const Icon(Icons.sports_score, color: Colors.white),
                label: const Text('Poner Resultados',
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/quinielas'),
                icon: const Icon(Icons.list_alt, color: Colors.white),
                label: const Text('Quinielas participantes',
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFB28735),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/pagos'),
                icon: const Icon(Icons.list_alt, color: Colors.white),
                label:
                    const Text('Pagos', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 252, 0, 189),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(color: Colors.white),

            // Checkbox
            CheckboxListTile(
              title: const Text("🔒 Bloquear quiniela",
                  style: TextStyle(color: Colors.white)),
              value: quinielaBloqueada,
              activeColor: Colors.deepPurple,
              onChanged: (bool? value) async {
                if (value != null) {
                  setState(() {
                    quinielaBloqueada = value;
                    if (!value) fechaBloqueo = null;
                  });

                  final updateData = {
                    'quiniela_bloqueada': value,
                    if (value) 'fecha_bloqueo': FieldValue.serverTimestamp(),
                    if (!value) 'fecha_bloqueo': null,
                  };

                  await _firestore
                      .collection('quinielas')
                      .doc(jornadaActiva)
                      .update(updateData);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value
                            ? '✅ Quiniela bloqueada. Los usuarios ya no pueden participar.'
                            : '🔓 Quiniela desbloqueada. Los usuarios pueden meter su quiniela.',
                      ),
                    ),
                  );
                }
              },
            ),

            if (quinielaBloqueada && fechaBloqueo != null)
              Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 8),
                child: Text(
                  'Bloqueada el: ${fechaBloqueo!.toDate().toLocal()}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),

            const Divider(color: Colors.white),

            // Ganadores
            FutureBuilder<QuerySnapshot>(
              future: _firestore
                  .collection('quinielas')
                  .doc(jornadaActiva)
                  .collection('ganadores')
                  .orderBy('aciertos', descending: true)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      '⚠️ No se pudo cargar información de los ganadores.',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;
                final maxAciertos = docs.first['aciertos'];
                final ganadoresEmpatados = docs
                    .where((doc) => doc['aciertos'] == maxAciertos)
                    .toList();

                return Padding(
                  padding: const EdgeInsets.only(left: 16.0, top: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🏆 Ganadores de la jornada:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      ...ganadoresEmpatados.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final nombre = data['nombre'] ?? 'Desconocido';
                        final correo = data['correo'] ?? 'No disponible';
                        final aciertos = data['aciertos'] ?? '¿?';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('👤 $nombre',
                                  style: TextStyle(color: Colors.white)),
                              Text('📧 Correo: $correo',
                                  style: TextStyle(color: Colors.white)),
                              Text('✅ Aciertos: $aciertos',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _userView() {
    if (jornadaActiva.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('quinielas').doc(jornadaActiva).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text("Error al cargar los datos."));
        }

        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final List? partidos = data?["partidos"];
        quinielaBloqueada = data?['quiniela_bloqueada'] ?? false;

        if (partidos == null || partidos.isEmpty) {
          return const Center(child: Text("Aún no hay partidos disponibles."));
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner del ganador de la jornada
              FutureBuilder<QuerySnapshot>(
                future: _firestore
                    .collection('quinielas')
                    .doc(jornadaActiva)
                    .collection('ganadores')
                    .orderBy('aciertos', descending: true)
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 0),
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 0),
                      child: Text(
                        'Error al cargar ganadores',
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  // Mostrar mensaje si está bloqueada y aún no hay ganadores
                  if (docs.isEmpty && quinielaBloqueada) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Text(
                              '🚫 La $jornadaActiva ha comenzado.',
                              style: TextStyle(
                                color: Color(0xFFB28735),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/quinielas');
                            },
                            icon:
                                const Icon(Icons.list_alt, color: Colors.black),
                            label: const Text(
                              'Ver quinielas participantes',
                              style: TextStyle(color: Colors.black),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFB28735),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 3,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Si no hay ganadores y no está bloqueada, no mostramos nada
                  if (docs.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final maxAciertos = docs.first['aciertos'];
                  final ganadoresEmpatados = docs
                      .where((doc) => doc['aciertos'] == maxAciertos)
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Texto del encabezado UNA SOLA VEZ
                      Container(
                        width: double.infinity,
                        color: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12),
                        child: Text(
                          '🏆 Ganador de la $jornadaActiva:',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFFB28735),
                          ),
                        ),
                      ),

                      // Lista de ganadores empatados (sin repetir encabezado)
                      ...ganadoresEmpatados.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final nombre = data['nombre'] ?? 'Desconocido';
                        final aciertos = data['aciertos'] ?? '¿?';

                        return Container(
                          width: double.infinity,
                          color: Colors.black,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '👤 $nombre',
                                style:
                                    const TextStyle(color: Color(0xFFB28735)),
                              ),
                              Text(
                                '✅ Aciertos: $aciertos',
                                style:
                                    const TextStyle(color: Color(0xFFB28735)),
                              ),
                            ],
                          ),
                        );
                      }),

                      // Botón UNA SOLA VEZ para ver la quiniela del ganador
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/quinielas');
                            },
                            icon: const Icon(Icons.list_alt,
                                color: Color(0xFFB28735)),
                            label: Text(
                              'Ver tabla de la $jornadaActiva',
                              style: TextStyle(
                                color: Color(0xFFB28735),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side:
                                    const BorderSide(color: Color(0xFFB28735)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Línea divisoria arriba del nombre
                  const Divider(color: Color(0xFFB28735)),
                  const SizedBox(height: 12),

                  // Nombre de la jornada centrado
                  Center(
                    child: Text(
                      jornadaActiva.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB28735),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFB28735)),
                ],
              ),

              // Número de participantes alineado a la izquierda
              Align(
                alignment: Alignment.centerLeft,
                child: FutureBuilder<AggregateQuerySnapshot>(
                  future: _firestore
                      .collection('quinielas')
                      .doc(jornadaActiva)
                      .collection('submissions')
                      .count()
                      .get(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.only(left: 8.0, bottom: 4),
                        child: SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Color(0xFFB28735)),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Padding(
                        padding: EdgeInsets.only(left: 8.0, bottom: 4),
                        child: Text(
                          'N.P: 0',
                          style: TextStyle(
                            color: Color(0xFFB28735),
                            fontSize: 14,
                          ),
                        ),
                      );
                    }

                    final count = snapshot.data?.count ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0, bottom: 4),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'N.P: ',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFB28735),
                              ),
                            ),
                            TextSpan(
                              text: '$count',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB28735),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Card(
                elevation: 4,
                color: Colors.black,
                shape: RoundedRectangleBorder(),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Builder(
                    builder: (context) {
                      // 🔥 Aquí está la magia para sincronizar tamaños y evitar el RangeError:
                      if (quinielaSeleccionada.length < partidos.length) {
                        quinielaSeleccionada = List.generate(
                          partidos.length,
                          (index) => index < quinielaSeleccionada.length
                              ? quinielaSeleccionada[index]
                              : null,
                        );
                      }

                      return Column(
                        children: List.generate(partidos.length, (i) {
                          final partido = partidos[i];
                          final imagenLocal = partido['imgLocal'];
                          final imagenVisitante = partido['imgVisitante'];
                          final horario = partido['horario'];

                          return StatefulBuilder(
                            builder: (context, setStatePartido) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Table(
                                    columnWidths: const {
                                      0: FlexColumnWidth(2),
                                      1: FixedColumnWidth(48),
                                      2: FlexColumnWidth(2),
                                    },
                                    children: [
                                      TableRow(
                                        children: [
                                          Center(
                                            child: Column(
                                              children: [
                                                if (imagenLocal != null)
                                                  Image.asset(
                                                    imagenLocal,
                                                    height: 40,
                                                    width: 40,
                                                    fit: BoxFit.contain,
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  partido['local'],
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFFB28735),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Center(
                                            child: Column(
                                              children: [
                                                const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 10),
                                                  child: Text(
                                                    'VS',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFFB28735),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                if (horario != null)
                                                  Text(
                                                    horario,
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Color(0xFFB28735),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Center(
                                            child: Column(
                                              children: [
                                                if (imagenVisitante != null)
                                                  Image.asset(
                                                    imagenVisitante,
                                                    height: 40,
                                                    width: 40,
                                                    fit: BoxFit.contain,
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  partido['visitante'],
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFFB28735),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      TableRow(
                                        children: List.generate(3, (j) {
                                          final opciones = [
                                            'Local',
                                            'Empate',
                                            'Visitante'
                                          ];
                                          final opcion = opciones[j];

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4.0),
                                            child: ChoiceChip(
                                              label: Text(opcion),
                                              selected:
                                                  quinielaSeleccionada[i] ==
                                                      opcion,
                                              onSelected: quinielaBloqueada ||
                                                      yaMetoQuiniela
                                                  ? null
                                                  : (selected) {
                                                      setStatePartido(() {
                                                        quinielaSeleccionada[
                                                                i] =
                                                            selected
                                                                ? opcion
                                                                : null;
                                                      });
                                                    },
                                              selectedColor:
                                                  const Color(0xFFB28735),
                                              backgroundColor:
                                                  const Color.fromARGB(
                                                      255, 184, 160, 117),
                                              disabledColor:
                                                  const Color.fromARGB(
                                                      255, 184, 160, 117),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                side: const BorderSide(
                                                  color: Color(0xFFB28735),
                                                  width: 0,
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                ],
                              );
                            },
                          );
                        }),
                      );
                    },
                  ),
                ),
              ),

              const Divider(color: Color(0xFFB28735)),
              const SizedBox(height: 10),

              Center(
                child: ElevatedButton(
                  onPressed: quinielaBloqueada || yaMetoQuiniela || isLoading
                      ? null
                      : () async {
                          if (quinielaSeleccionada.contains(null)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Completa la quiniela antes de enviarla')),
                            );
                            return;
                          }

                          await _enviarQuinielaYRedirigirPago();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLoading
                        ? Color.fromARGB(
                            255, 187, 156, 99) // Color del botón mientras carga
                        : Color(0xFFB28735),
                    disabledBackgroundColor: Color.fromARGB(255, 187, 156, 99),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.black),
                        ) // Indicador de carga
                      : const Text('Meter Quiniela'),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Future<void> _enviarQuinielaYRedirigirPago() async {
    if (quinielaSeleccionada.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa la quiniela antes de enviarla')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final quiniela = quinielaSeleccionada.map((e) => e!).toList();
    final uid = user!.uid;
    final email = user!.email;
    final nombre = user!.displayName ?? 'Anónimo';

    try {
      // Obtener jornada activa
      final jornadaDoc =
          await _firestore.collection('config').doc('jornada_activa').get();
      final jornadaData = jornadaDoc.data();
      final nombreJornada = jornadaData?['jornada'] ?? 'desconocida';

      // 1️⃣ Guardar quiniela
      await _firestore
          .collection('quinielas')
          .doc(nombreJornada)
          .collection('submissions')
          .add({
        'respuestas': quiniela,
        'timestamp': FieldValue.serverTimestamp(),
        'usuario_id': uid,
        'email': email,
        'nombre': nombre,
        'estatus': 'Pendiente',
      });

      // 2️⃣ Registrar intento de pago
      await _firestore.collection('pagos_quiniela').add({
        'usuario_id': uid,
        'correo': email,
        'nombre': nombre,
        'monto': 25.0,
        'createdAt': FieldValue.serverTimestamp(),
        'jornada': nombreJornada,
      });

      // 3️⃣ Redirigir a Stripe
      await launchUrl(
        Uri.parse(stripeCheckoutUrl),
        customTabsOptions: const CustomTabsOptions(
          showTitle: false,
        ),
      );

      if (mounted) {
        setState(() {
          // Redirecciona a la pantalla de quinielas del usuario
          Navigator.pushReplacementNamed(context, '/quinielasusuario');
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Quiniela enviada con éxito! 🤑')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
