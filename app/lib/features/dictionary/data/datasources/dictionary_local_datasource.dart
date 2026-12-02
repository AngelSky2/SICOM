import '../../domain/entities/sign_entry.dart';

/// Catálogo local de señas soportadas por el modelo.
/// Las descripciones son orientativas: ajústalas a la lengua de señas
/// que uses en tu dataset (LSM, LSE, LSC, etc.).
class DictionaryLocalDataSource {
  const DictionaryLocalDataSource();

  List<SignEntry> getAll() => const [
        SignEntry(
          label: 'hola',
          title: 'Hola',
          category: 'Saludos',
          description: 'Saludo básico para iniciar una conversación.',
          steps: ['Mano abierta a la altura de la frente', 'Mueve la mano hacia afuera'],
          videoAsset: 'assets/videos/hola.mp4',
        ),
        SignEntry(
          label: 'gracias',
          title: 'Gracias',
          category: 'Cortesía',
          description: 'Expresa agradecimiento.',
          steps: ['Dedos juntos tocando el mentón', 'Lleva la mano hacia adelante'],
          videoAsset: 'assets/videos/gracias.mp4',
        ),
        SignEntry(
          label: 'por_favor',
          title: 'Por favor',
          category: 'Cortesía',
          description: 'Petición amable.',
          steps: ['Mano abierta sobre el pecho', 'Movimiento circular'],
          videoAsset: 'assets/videos/por_favor.mp4',
        ),
        SignEntry(
          label: 'si',
          title: 'Sí',
          category: 'Respuestas',
          description: 'Afirmación.',
          steps: ['Puño cerrado', 'Movimiento de arriba hacia abajo'],
          videoAsset: 'assets/videos/si.mp4',
        ),
        SignEntry(
          label: 'no',
          title: 'No',
          category: 'Respuestas',
          description: 'Negación.',
          steps: ['Dedo índice levantado', 'Movimiento lateral'],
          videoAsset: 'assets/videos/no.mp4',
        ),
        SignEntry(
          label: 'ayuda',
          title: 'Ayuda',
          category: 'Emergencia',
          description: 'Solicitar ayuda.',
          steps: ['Puño con pulgar arriba sobre la palma contraria', 'Eleva ambas manos'],
          videoAsset: 'assets/videos/ayuda.mp4',
        ),
        SignEntry(
          label: 'agua',
          title: 'Agua',
          category: 'Necesidades',
          description: 'Pedir agua.',
          steps: ['Letra "W" con la mano', 'Toca el mentón dos veces'],
          videoAsset: 'assets/videos/agua.mp4',
        ),
        SignEntry(
          label: 'te_quiero',
          title: 'Te quiero',
          category: 'Emociones',
          description: 'Expresar cariño.',
          steps: ['Extiende pulgar, índice y meñique', 'Dirige la palma hacia la persona'],
          videoAsset: 'assets/videos/te_quiero.mp4',
        ),
      ];
}
