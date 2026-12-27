/// Adresse de l'API. Au lancement :
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
/// 10.0.2.2 désigne votre PC depuis l'émulateur Android.
const String kDefaultBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

/// Frais affichés avant la commande (DELIVERY_FEE côté serveur). Le serveur reste
/// l'autorité : en cas d'écart il répond PRICE_CHANGED et l'utilisateur confirme.
const int kDeliveryFee = 1000;
