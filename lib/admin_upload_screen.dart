import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUploadScreen extends StatefulWidget {
  const AdminUploadScreen({super.key});

  @override
  State<AdminUploadScreen> createState() => _AdminUploadScreenState();
}

class _AdminUploadScreenState extends State<AdminUploadScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _nuevaJornadaController = TextEditingController();

  List<TextEditingController> localControllers = [];
  List<TextEditingController> visitanteControllers = [];
  List<TextEditingController> horarioControllers = [];
  List<String?> imagenesLocal = [];
  List<String?> imagenesVisitante = [];

  List<String> jornadasDisponibles = [];
  String jornadaActiva = '';

  final List<String> imagenesEquipos = [
    'assets/imagesEquipos/cruzazul.png',
    'assets/imagesEquipos/america.png',
    'assets/imagesEquipos/atlas.png',
    'assets/imagesEquipos/chivas.png',
    'assets/imagesEquipos/juarez.png',
    'assets/imagesEquipos/leon.png',
    'assets/imagesEquipos/mazatlan.png',
    'assets/imagesEquipos/monterrey.png',
    'assets/imagesEquipos/necaxa.png',
    'assets/imagesEquipos/pachuca.png',
    'assets/imagesEquipos/puebla.png',
    'assets/imagesEquipos/pumas.png',
    'assets/imagesEquipos/queretaro.png',
    'assets/imagesEquipos/sanluis.png',
    'assets/imagesEquipos/santos.png',
    'assets/imagesEquipos/tigres.png',
    'assets/imagesEquipos/tijuana.png',
    'assets/imagesEquipos/toluca.png',
    //premier
    'assets/imagesEquipos/arsenal.png',
    'assets/imagesEquipos/chelsea.png',
    'assets/imagesEquipos/astonVilla.png',
    'assets/imagesEquipos/manchesterUnited.png',
    'assets/imagesEquipos/newcastle.png',
    'assets/imagesEquipos/tottenham.png',
    'assets/imagesEquipos/manchesterCity.png',
    //portugal
    'assets/imagesEquipos/benfica.png',
    'assets/imagesEquipos/braga.png',
    'assets/imagesEquipos/porto.png',
    //argentina
    'assets/imagesEquipos/independiente.png',
    'assets/imagesEquipos/riverplate.png',
    'assets/imagesEquipos/boca.png',
    //brasil
    'assets/imagesEquipos/cruzeiro.png',
    'assets/imagesEquipos/palmeiras.png',
    'assets/imagesEquipos/internacional.png',
    'assets/imagesEquipos/fluminense.png',
    'assets/imagesEquipos/rbBragantino.png',
    'assets/imagesEquipos/vascoDaGama.png',
    'assets/imagesEquipos/botafogo.png',
    'assets/imagesEquipos/flamengo.png',
    //mls
    'assets/imagesEquipos/vancouver.png',
    'assets/imagesEquipos/laFc.png',
    'assets/imagesEquipos/miami.png',
    'assets/imagesEquipos/seattle.png',
    'assets/imagesEquipos/sanDiedo.png',
    'assets/imagesEquipos/atlantaUnited.png',
    'assets/imagesEquipos/montreal.png',
    'assets/imagesEquipos/cincinnati.png',
    'assets/imagesEquipos/coloradorapids.png',
    'assets/imagesEquipos/columbuscrew.png',
    'assets/imagesEquipos/houston-dynamo.png',
    'assets/imagesEquipos/los-angeles-galaxy.png',
    'assets/imagesEquipos/minnesota-united-fc.png',
    'assets/imagesEquipos/new-york-city.png',
    'assets/imagesEquipos/new-york-red-bulls.png',
    'assets/imagesEquipos/orlando-city.png',
    'assets/imagesEquipos/portland-timbers.png',
    'assets/imagesEquipos/real-salt-lake.png',
    'assets/imagesEquipos/charlotte.png',
    //italia
    'assets/imagesEquipos/interDeMilan.png',
    'assets/imagesEquipos/juventus.png',
    //francia
    'assets/imagesEquipos/psg.png',
    //españa
    'assets/imagesEquipos/atleticodeMadrid.png',
    'assets/imagesEquipos/realMadrid.png',
    //alemania
    'assets/imagesEquipos/bayer.png',
    'assets/imagesEquipos/Dortmund.png',
    'assets/imagesEquipos/salzburg.png',
    //otros
    'assets/imagesEquipos/alHilal.png',
    'assets/imagesEquipos/udg.png',
    'assets/imagesEquipos/tapatio.png',
    'assets/imagesEquipos/Al Ahly SC.png',
    'assets/imagesEquipos/auckland.png',
    'assets/imagesEquipos/EspéranceTunis.png',
    'assets/imagesEquipos/urawaReds.png',
    'assets/imagesEquipos/UlsanHyundai.png',
    'assets/imagesEquipos/Wydad.png',
    'assets/imagesEquipos/AlAinFc.png',
    'assets/imagesEquipos/Mamelodi.png',
    //selecciones
    'assets/imagesEquipos/camerun.png',
    'assets/imagesEquipos/nigeria.png',
    'assets/imagesEquipos/uruguay.png',
    'assets/imagesEquipos/mexico.png',
    'assets/imagesEquipos/korea.png',
    'assets/imagesEquipos/noruega.png',
    'assets/imagesEquipos/turquia.png',
    'assets/imagesEquipos/suiza.png',
    'assets/imagesEquipos/ucrania.png',
    'assets/imagesEquipos/canada.png',
    'assets/imagesEquipos/usa.png',
    'assets/imagesEquipos/bolivia.png',
    'assets/imagesEquipos/venezuela.png',
    'assets/imagesEquipos/peru.png',
    'assets/imagesEquipos/italia.png',
    'assets/imagesEquipos/portugal.png',
    'assets/imagesEquipos/alemania.png',
    'assets/imagesEquipos/francia.png',
    'assets/imagesEquipos/españa.png',
    'assets/imagesEquipos/colombia.png',
    'assets/imagesEquipos/trinidadytobago.png',
    'assets/imagesEquipos/haiti.png',
    'assets/imagesEquipos/ArabiaSaudita.png',
    'assets/imagesEquipos/Panama.png',
    'assets/imagesEquipos/Guatemala.png',
    'assets/imagesEquipos/jamaica.png',
    'assets/imagesEquipos/RepublicaDominicana.png',
    'assets/imagesEquipos/Honduras.png',
    'assets/imagesEquipos/Salvador.png',
    'assets/imagesEquipos/costaRica.png',
    'assets/imagesEquipos/inglaterra.png',
    'assets/imagesEquipos/polonia.png',
    'assets/imagesEquipos/Dinamarca.png',
    'assets/imagesEquipos/Suecia.png',
  ];

  @override
  void initState() {
    super.initState();
    _agregarPartido(); // Inicializa con un partido
    _obtenerJornadaActiva();
    _cargarJornadasDisponibles();
  }

  @override
  void dispose() {
    for (final controller in [
      ...localControllers,
      ...visitanteControllers,
      ...horarioControllers
    ]) {
      controller.dispose();
    }
    _nuevaJornadaController.dispose();
    super.dispose();
  }

  void _agregarPartido() {
    setState(() {
      localControllers.add(TextEditingController());
      visitanteControllers.add(TextEditingController());
      horarioControllers.add(TextEditingController());
      imagenesLocal.add(null);
      imagenesVisitante.add(null);
    });
  }

  Future<void> _obtenerJornadaActiva() async {
    final doc =
        await _firestore.collection('config').doc('jornada_activa').get();
    final data = doc.data();
    if (data != null && data['jornada'] != null) {
      setState(() {
        jornadaActiva = data['jornada'];
      });
      await _cargarPartidosDeJornada();
    }
  }

  Future<void> _cargarPartidosDeJornada() async {
    if (jornadaActiva.isEmpty) return;

    final doc =
        await _firestore.collection('quinielas').doc(jornadaActiva).get();
    final data = doc.data();

    if (data != null && data['partidos'] != null) {
      final List partidosFirestore = data['partidos'];

      localControllers.clear();
      visitanteControllers.clear();
      horarioControllers.clear();
      imagenesLocal.clear();
      imagenesVisitante.clear();

      for (final partido in partidosFirestore) {
        localControllers
            .add(TextEditingController(text: partido['local'] ?? ''));
        visitanteControllers
            .add(TextEditingController(text: partido['visitante'] ?? ''));
        horarioControllers
            .add(TextEditingController(text: partido['horario'] ?? ''));
        imagenesLocal.add(partido['imgLocal']);
        imagenesVisitante.add(partido['imgVisitante']);
      }
    }

    setState(() {});
  }

  Future<void> _cargarJornadasDisponibles() async {
    final snapshot = await _firestore.collection('quinielas').get();
    final jornadas = snapshot.docs.map((doc) => doc.id).toList();
    setState(() {
      jornadasDisponibles = jornadas;
      if (!jornadasDisponibles.contains(jornadaActiva)) {
        jornadaActiva =
            jornadasDisponibles.isNotEmpty ? jornadasDisponibles.first : '';
      }
    });
  }

  Future<void> _establecerJornadaActiva(String jornada) async {
    setState(() {
      jornadaActiva = jornada;
    });

    await _firestore
        .collection('config')
        .doc('jornada_activa')
        .set({'jornada': jornada});
    await _cargarPartidosDeJornada();
  }

  Future<void> _crearNuevaJornada() async {
    String nombre = _nuevaJornadaController.text.trim();
    if (nombre.isEmpty) return;
    if (jornadasDisponibles.contains(nombre)) return;

    await _firestore.collection('quinielas').doc(nombre).set({});
    await _establecerJornadaActiva(nombre);
    _nuevaJornadaController.clear();
    await _cargarJornadasDisponibles();
  }

  Future<void> _guardarPartidos() async {
    List<Map<String, String>> partidos = [];
    for (int i = 0; i < localControllers.length; i++) {
      final local = localControllers[i].text.trim();
      final visitante = visitanteControllers[i].text.trim();
      final horario = horarioControllers[i].text.trim();
      final imgLocal = imagenesLocal[i];
      final imgVisitante = imagenesVisitante[i];

      if (local.isEmpty ||
          visitante.isEmpty ||
          horario.isEmpty ||
          imgLocal == null ||
          imgVisitante == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Completa todos los campos e imágenes.')),
        );
        return;
      }

      partidos.add({
        'local': local,
        'visitante': visitante,
        'horario': horario,
        'imgLocal': imgLocal,
        'imgVisitante': imgVisitante,
      });
    }

    await _firestore
        .collection('quinielas')
        .doc(jornadaActiva)
        .set({'partidos': partidos});
    Navigator.pop(context);
  }

  Widget buildDropdownImagen(
      {required String? valorSeleccionado,
      required void Function(String?) onChanged}) {
    return DropdownButton<String>(
      value: valorSeleccionado,
      hint: const Text('Seleccionar imagen'),
      isExpanded: true,
      items: imagenesEquipos.map((ruta) {
        final nombre = ruta.split('/').last.split('.').first;
        return DropdownMenuItem<String>(
          value: ruta,
          child: Row(
            children: [
              Image.asset(ruta, width: 30, height: 30),
              const SizedBox(width: 8),
              Text(nombre.toUpperCase()),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Subir Partidos',
          style: TextStyle(
            color: Color(0xFFB28735), // Dorado
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Color(0xFFB28735)),
      ),
      backgroundColor: Colors.black, // Fondo oscuro elegante
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Seleccionar Jornada Activa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB28735),
            ),
          ),
          DropdownButton<String>(
            dropdownColor: Colors.black,
            value: jornadaActiva,
            hint: const Text(
              'Selecciona una jornada',
              style: TextStyle(color: Color(0xFFB28735)),
            ),
            isExpanded: true,
            style: const TextStyle(color: Color(0xFFB28735)),
            items: jornadasDisponibles.map((jornada) {
              return DropdownMenuItem(
                value: jornada,
                child: Text(jornada,
                    style: const TextStyle(color: Color(0xFFB28735))),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) _establecerJornadaActiva(value);
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Crear Nueva Jornada',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB28735),
            ),
          ),
          TextField(
            controller: _nuevaJornadaController,
            style: const TextStyle(color: Color(0xFFB28735)),
            decoration: const InputDecoration(
              labelText: 'Nombre de la jornada',
              labelStyle: TextStyle(color: Color(0xFFB28735)),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFB28735)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFFFD700)),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _crearNuevaJornada,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB28735),
              foregroundColor: Colors.black,
            ),
            child: const Text('Crear Jornada'),
          ),
          const Divider(color: Color(0xFFB28735)),
          const Text(
            'Partidos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB28735),
            ),
          ),
          ...List.generate(localControllers.length, (index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Partido ${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB28735),
                  ),
                ),
                TextField(
                  controller: localControllers[index],
                  style: const TextStyle(color: Color(0xFFB28735)),
                  decoration: const InputDecoration(
                    labelText: 'Equipo Local',
                    labelStyle: TextStyle(color: Color(0xFFB28735)),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFB28735)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
                buildDropdownImagen(
                  valorSeleccionado: imagenesLocal[index],
                  onChanged: (value) =>
                      setState(() => imagenesLocal[index] = value),
                ),
                TextField(
                  controller: visitanteControllers[index],
                  style: const TextStyle(color: Color(0xFFB28735)),
                  decoration: const InputDecoration(
                    labelText: 'Equipo Visitante',
                    labelStyle: TextStyle(color: Color(0xFFB28735)),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFB28735)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
                buildDropdownImagen(
                  valorSeleccionado: imagenesVisitante[index],
                  onChanged: (value) =>
                      setState(() => imagenesVisitante[index] = value),
                ),
                TextField(
                  controller: horarioControllers[index],
                  style: const TextStyle(color: Color(0xFFB28735)),
                  decoration: const InputDecoration(
                    labelText: 'Horario',
                    labelStyle: TextStyle(color: Color(0xFFB28735)),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFB28735)),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
                const Divider(color: Color(0xFFB28735)),
              ],
            );
          }),
          ElevatedButton.icon(
            onPressed: _agregarPartido,
            icon: const Icon(Icons.add, color: Colors.black),
            label: const Text('Agregar Partido'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB28735),
              foregroundColor: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _guardarPartidos,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB28735),
              foregroundColor: Colors.black,
            ),
            child: const Text('Guardar Partidos'),
          ),
        ],
      ),
    );
  }
}
