const functions = require("firebase-functions");
const admin = require("firebase-admin");
const mercadopago = require("mercadopago");

admin.initializeApp();

// ✅ Nuevo estilo para inicializar el cliente con el SDK moderno
const mp = new mercadopago.MercadoPagoConfig({
  accessToken: "APP_USR-8283316508860197-050514-b7fdae2c55a03587b9d4a4f843f69108-565715491",
});

exports.createPayment = functions.https.onCall(async (data, context) => {
  try {
    const { amount, userId, quinielaId } = data;

    if (!userId || !quinielaId || !amount) {
      throw new functions.https.HttpsError("invalid-argument", "Faltan parámetros.");
    }

    const preference = {
      items: [
        {
          title: "Pago Quiniela",
          quantity: 1,
          unit_price: parseFloat(amount),
          currency_id: "MXN",
        },
      ],
      back_urls: {
        success: "quinigold://pago_exitoso",
        failure: "quinigold://pago_fallido",
        pending: "quinigold://pago_pendiente",
      },
      auto_return: "approved",
      metadata: {
        userId,
        quinielaId,
      },
    };

    // ✅ Usamos el nuevo client para crear la preferencia
    const response = await mp.preference.create({ body: preference });

    return {
      init_point: response.init_point,
    };
  } catch (error) {
    console.error("Error en createPayment:", error);
    throw new functions.https.HttpsError("internal", "Error al crear el pago.");
  }
});
