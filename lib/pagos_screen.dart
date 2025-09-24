import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String jornadaActiva = '';
  List<Map<String, dynamic>> submissions = [];
  List<Map<String, dynamic>> pagos = [];
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    await _obtenerJornadaActiva();
    await _cargarQuinielas();
    await _cargarPagos();
  }

  Future<void> _obtenerJornadaActiva() async {
    final doc =
        await _firestore.collection('config').doc('jornada_activa').get();
    final data = doc.data();
    if (data != null && data['jornada'] != null) {
      setState(() {
        jornadaActiva = data['jornada'];
      });
    }
  }

  Future<void> _cargarQuinielas() async {
    if (jornadaActiva.isEmpty) return;

    final snapshot = await _firestore
        .collection('quinielas')
        .doc(jornadaActiva)
        .collection('submissions')
        .get();

    final quinielas = snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'email': data['email'] ?? '',
        'nombre': data['nombre'] ?? '',
        'usuario_id': data['usuario_id'] ?? '',
        'timestamp': data['timestamp']?.toDate(),
        'estatus': data['estatus'] ?? 'pendiente',
      };
    }).toList();

    setState(() {
      submissions = quinielas;
    });
  }

  Future<void> _cargarPagos() async {
    if (jornadaActiva.isEmpty) return;

    final snapshot = await _firestore
        .collection('pagos_quiniela')
        .where('jornada', isEqualTo: jornadaActiva)
        .get();

    final pagosList = snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'correo': data['correo'] ?? '',
        'nombre': data['nombre'] ?? '',
        'usuario_id': data['usuario_id'] ?? '',
        'jornada': data['jornada'] ?? '',
        'createdAt': data['createdAt']?.toDate(),
      };
    }).toList();

    setState(() {
      pagos = pagosList;
    });
  }

  Future<void> _eliminarPago(String usuarioId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar pago'),
        content: const Text('¿Estás seguro de eliminar este pago?'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final snapshot = await _firestore
          .collection('pagos_quiniela')
          .where('usuario_id', isEqualTo: usuarioId)
          .where('jornada', isEqualTo: jornadaActiva)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pago eliminado correctamente')),
      );

      await _cargarPagos();
    }
  }

  Future<void> _eliminarQuiniela(String submissionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de eliminar esta quiniela?'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestore
          .collection('quinielas')
          .doc(jornadaActiva)
          .collection('submissions')
          .doc(submissionId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiniela eliminada correctamente')),
      );

      await _cargarQuinielas();
    }
  }

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return '';
    return DateFormat('dd/MM/yyyy HH:mm').format(fecha);
  }

  Future<void> _marcarComoPagado(String submissionId) async {
    await _firestore
        .collection('quinielas')
        .doc(jornadaActiva)
        .collection('submissions')
        .doc(submissionId)
        .update({'estatus': 'pagado'});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Estatus actualizado a PAGADO')),
    );

    await _cargarQuinielas(); // Recargar los datos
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
      body: jornadaActiva.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Jornada activa: $jornadaActiva',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB28735),
                      )),
                  const SizedBox(height: 16),
                  const Text('📋 Quinielas Metidas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB28735),
                      )),
                  const SizedBox(height: 8),
                  ...submissions.map((q) => Card(
                        child: ListTile(
                          title: Text(q['nombre']),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Email: ${q['email']}'),
                              Text('Usuario ID: ${q['usuario_id']}'),
                              Text('Fecha: ${_formatearFecha(q['timestamp'])}'),
                              Text(
                                'Estatus: ${q['estatus']}',
                                style: TextStyle(
                                  color:
                                      q['estatus'].toString().toLowerCase() ==
                                              'pagado'
                                          ? Colors.green
                                          : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          trailing: Wrap(
                            direction: Axis.vertical,
                            spacing: 4,
                            children: [
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _eliminarQuiniela(q['id']),
                              ),
                              if (q['estatus'].toString().toLowerCase() ==
                                  'pendiente')
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    minimumSize: const Size(50, 30),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                  ),
                                  onPressed: () => _marcarComoPagado(q['id']),
                                  child: const Text(
                                    'Pagar',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 32),
                  const Text('💰 Pagos Registrados',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB28735))),
                  const SizedBox(height: 8),
                  ...pagos.map((p) => Card(
                        child: ListTile(
                          title: Text(p['nombre']),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Correo: ${p['correo']}'),
                              Text('Usuario ID: ${p['usuario_id']}'),
                              Text(
                                  'Fecha de pago: ${_formatearFecha(p['createdAt'])}'),
                              Text('Jornada: ${p['jornada']}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminarPago(p['usuario_id']),
                          ),
                        ),
                      )),
                ],
              ),
            ),
    );
  }
}
