import 'package:flutter/material.dart';
import 'package:flutter_custom_tabs/flutter_custom_tabs.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DepositScreen extends StatelessWidget {
  const DepositScreen({super.key});

  // Tu link directo de Stripe (Checkout pre-creado)
  static const stripeCheckoutUrl =
      'https://buy.stripe.com/6oU14n6VJ0IafNa7uA8ww00';

  Future<void> _pagarConStripe(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Obtener jornada activa desde Firestore
      final jornadaDoc = await FirebaseFirestore.instance
          .collection('config')
          .doc('jornada_activa')
          .get();

      final jornadaData = jornadaDoc.data();
      final nombreJornada = jornadaData?['jornada'] ?? 'desconocida';

      // Guardar intento de pago
      await FirebaseFirestore.instance.collection('pagos_quiniela').add({
        'usuario_id': user.uid,
        'correo': user.email,
        'nombre': user.displayName ?? 'Sin nombre',
        'monto': 25.0,
        'createdAt': FieldValue.serverTimestamp(),
        'jornada': nombreJornada, // 🟢 Aquí se guarda la jornada activa
      });

      // Abrir Stripe Checkout en navegador
      await launchUrl(
        Uri.parse(stripeCheckoutUrl),
        customTabsOptions: const CustomTabsOptions(
          showTitle: false,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar el pago: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pagar con Tarjeta')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _pagarConStripe(context),
          child: const Text('Pagar con Stripe'),
        ),
      ),
    );
  }
}
