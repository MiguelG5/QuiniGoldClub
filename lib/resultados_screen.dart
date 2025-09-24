import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ResultadosScreen extends StatefulWidget {
  const ResultadosScreen({super.key});

  @override
  State<ResultadosScreen> createState() => _ResultadosScreenState();
}

class _ResultadosScreenState extends State<ResultadosScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<String?> resultados = [];
  List<String> opciones = ['Local', 'Empate', 'Visitante', 'Cancelado'];
  List<Map<String, dynamic>> partidos = [];
  String? jornadaSeleccionada;
  List<String> jornadasDisponibles = [];

  @override
  void initState() {
    super.initState();
    _cargarJornadasDisponibles().then((_) {
      _obtenerJornadaActiva();
    });
  }

  Future<void> _cargarJornadasDisponibles() async {
    final snapshot = await _firestore.collection('quinielas').get();
    if (snapshot.docs.isNotEmpty) {
      setState(() {
        jornadasDisponibles = snapshot.docs.map((doc) => doc.id).toList();
      });
    }
  }

  Future<void> _cargarPartidos(String jornada) async {
    final snapshot =
        await _firestore.collection('quinielas').doc(jornada).get();
    if (snapshot.exists) {
      final partidosData =
          List<Map<String, dynamic>>.from(snapshot.data()?['partidos'] ?? []);
      final resultadosData = List<String?>.from(
          snapshot.data()?['resultados'] ??
              List.filled(partidosData.length, null));

      setState(() {
        partidos = partidosData;
        resultados = List<String?>.from(resultadosData);
        if (resultados.length < partidos.length) {
          resultados.length = partidos.length;
        }
      });
    }
  }

  Future<void> _guardarResultadoIndividual(int index) async {
    if (resultados[index] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Selecciona un resultado primero')),
      );
      return;
    }

    try {
      final docRef =
          _firestore.collection('quinielas').doc(jornadaSeleccionada);
      final jornadaSnapshot = await docRef.get();

      List<String?> resultadosActuales = List<String?>.from(
          jornadaSnapshot.data()?['resultados'] ??
              List.filled(partidos.length, null));

      resultadosActuales[index] = resultados[index];

      await docRef.update({'resultados': resultadosActuales});

      bool ganadoresActualizados =
          await _calcularAciertosUsuarios(resultadosActuales);

      String message = '✅ Resultado guardado y aciertos actualizados';
      if (ganadoresActualizados) {
        message += '\n¡Ganadores actualizados!';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e')),
      );
    }
  }

  Future<bool> _calcularAciertosUsuarios(
      List<String?> resultadosGuardados) async {
    bool todosResultadosCompletos =
        resultadosGuardados.every((resultado) => resultado != null);

    final docRef = _firestore.collection('quinielas').doc(jornadaSeleccionada);
    final submissionsSnapshot = await docRef.collection('submissions').get();

    List<QueryDocumentSnapshot> docs = submissionsSnapshot.docs;
    List<int> aciertosList = [];

    // Primera pasada: calcular aciertos y actualizar en submissions
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final respuestas = List<String>.from(data['respuestas'] ?? []);
      int aciertos = 0;

      for (int i = 0; i < resultadosGuardados.length; i++) {
        if (i < respuestas.length &&
            resultadosGuardados[i] != null &&
            respuestas[i] == resultadosGuardados[i]) {
          aciertos++;
        }
      }

      aciertosList.add(aciertos);
      await doc.reference.update({
        'aciertos': aciertos,
        'esGanador': false,
      });
    }

    if (!todosResultadosCompletos) return false;

    // Segunda pasada: encontrar máximos y marcar ganadores
    int maxAciertos = aciertosList.isNotEmpty
        ? aciertosList.reduce((a, b) => a > b ? a : b)
        : 0;

    // Limpiar ganadores anteriores
    final ganadoresRef = docRef.collection('ganadores');
    final ganadoresPrevios = await ganadoresRef.get();
    for (final g in ganadoresPrevios.docs) {
      await g.reference.delete();
    }

    // Guardar nuevos ganadores
    for (int i = 0; i < docs.length; i++) {
      final doc = docs[i];
      final data = doc.data() as Map<String, dynamic>;
      final esGanador = aciertosList[i] == maxAciertos;

      await doc.reference.update({'esGanador': esGanador});

      if (esGanador) {
        await ganadoresRef.add({
          'nombre': data['nombre'] ?? 'Desconocido',
          'correo': data['email'] ?? 'No disponible',
          'aciertos': aciertosList[i],
          'fecha': FieldValue.serverTimestamp(),
        });
      }
    }

    return true;
  }

  Future<void> _obtenerJornadaActiva() async {
    try {
      final configSnapshot =
          await _firestore.collection('config').doc('jornada_activa').get();
      final activa = configSnapshot.data()?['jornada'];
      if (activa != null && jornadasDisponibles.contains(activa)) {
        setState(() {
          jornadaSeleccionada = activa;
        });
        await _cargarPartidos(activa);
      }
    } catch (e) {
      print('Error al obtener la jornada activa: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Resultados de la jornada')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: jornadaSeleccionada,
              onChanged: (String? nuevaJornada) {
                setState(() {
                  jornadaSeleccionada = nuevaJornada;
                  _cargarPartidos(nuevaJornada!);
                });
              },
              items: jornadasDisponibles
                  .map(
                    (jornada) => DropdownMenuItem<String>(
                      value: jornada,
                      child: Text(' $jornada'),
                    ),
                  )
                  .toList(),
            ),
          ),
          jornadaSeleccionada == null || partidos.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: ListView.builder(
                    itemCount: partidos.length,
                    itemBuilder: (context, index) {
                      final partido = partidos[index];
                      final nombrePartido =
                          '${partido['local'] ?? 'Desconocido'} vs ${partido['visitante'] ?? 'Desconocido'}';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(nombrePartido,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              Column(
                                children: opciones.map((opcion) {
                                  return RadioListTile<String>(
                                    title: Text(opcion),
                                    value: opcion,
                                    groupValue: resultados[index],
                                    onChanged: (value) {
                                      setState(() {
                                        resultados[index] = value;
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _guardarResultadoIndividual(index),
                                  icon: const Icon(Icons.save),
                                  label: const Text("Guardar"),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.emoji_events),
              label: const Text('Ver ganador de la quiniela'),
              onPressed: () async {
                final updated = await _calcularAciertosUsuarios(resultados);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(updated
                        ? '🏆 Ganadores actualizados exitosamente.'
                        : '⚠️ No se pudieron calcular los ganadores. ¿Faltan resultados?'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
