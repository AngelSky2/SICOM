/// Constantes del modelo de ML.
///
/// DEBEN coincidir con `ml/src/config.py`. Si cambias uno, cambia el otro.
abstract final class MlConstants {
  static const int sequenceLength = 30;
  static const int landmarksPerHand = 21;
  static const int coordsPerLandmark = 3;
  static const int numHands = 2;
  static const int featuresPerHand = landmarksPerHand * coordsPerLandmark; // 63
  static const int numFeatures = numHands * featuresPerHand; // 126

  /// Cada cuántos frames nuevos se ejecuta la inferencia (ventana deslizante).
  /// La LSTM tarda pocos ms en el celular, así que se puede correr seguido:
  /// con 2 la palabra aparece mucho antes que con 5.
  static const int inferenceStride = 2;

  /// Cuántas predicciones iguales seguidas se necesitan para aceptar una seña.
  /// Con 2 (y el umbral de confianza) ya es estable y responde más rápido que con 3.
  static const int stabilityWindow = 2;

  static const String modelAsset = 'assets/models/sign_lstm.tflite';
  static const String labelsAsset = 'assets/models/labels.txt';
}
