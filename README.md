# SICOM

App móvil que reconoce señas con la cámara del celular y las dice en voz alta. Está pensada para personas sordas o con dificultades del habla.

La app detecta las manos con MediaPipe, clasifica el movimiento con una red LSTM y lee el resultado con la voz del teléfono. El reconocimiento se hace en el celular: no hay servidor y el video no sale del dispositivo.

## Contenido

- [Estado](#estado)
- [Tecnologías](#tecnologías)
- [Cómo funciona](#cómo-funciona)
- [Instalación](#instalación)
- [Entrenar el modelo](#entrenar-el-modelo)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Datos de entrada del modelo](#datos-de-entrada-del-modelo)
- [Configuración](#configuración)
- [Problemas comunes](#problemas-comunes)
- [Pendiente](#pendiente)

## Estado

| Parte | Estado |
|---|---|
| Traductor con cámara, puntos de la mano y voz | Listo en Android |
| Modelo LSTM | Entrenado con 9 señas |
| Diccionario | 8 señas, cada una con su video |
| Historial y ajustes | Listo |
| Temas azul y verde | Listo |
| iOS | Falta la parte nativa de MediaPipe |

La app se ha probado en un Tecno Pova 5 Pro.

Señas que reconoce el modelo: hola, gracias, por favor, sí, no, ayuda, agua, te quiero y "apruébenos por favor". Esta última todavía no está en el diccionario.

### Resultados del modelo

El dataset tiene 402 grabaciones hechas con webcam: 80 de "hola", 42 de "gracias" y 40 de cada una de las demás. El 15 % (61 grabaciones) no se usa para ajustar los pesos. De esas 61, el modelo acierta 60 (98 %), y la versión TFLite da las mismas respuestas que la de Keras.

Ese número hay que tomarlo con cuidado: esas 61 grabaciones también se usan para decidir cuándo parar el entrenamiento, y son de la misma webcam. La precisión en el celular no se ha medido.

## Tecnologías

| Tecnología | Versión | Para qué se usa | Estado |
|---|---|---|---|
| Flutter / Dart | 3.47 / ^3.13 | La app | Funciona |
| MediaPipe Tasks Vision | 0.10.35 | Detectar las manos en Android | Funciona; falta iOS |
| tflite_flutter | ^0.12.1 | Ejecutar la LSTM en el celular | Funciona |
| TensorFlow / Keras | 2.16.1 | Entrenar la LSTM en la PC | Funciona |
| MediaPipe (Python) | 0.10.14 | Sacar los puntos al grabar el dataset | Funciona |
| OpenCV | 4.10 | Usar la webcam en los scripts | Funciona |
| camera | ^0.12.2 | Cámara del celular | Funciona |
| flutter_tts | ^4.2.5 | Voz | Funciona |
| video_player | ^2.14.1 | Videos del diccionario | Integrado |
| provider | ^6.1.5 | Estado de las pantallas | Funciona |
| get_it | ^9.3.0 | Inyección de dependencias | Funciona |
| shared_preferences | ^2.5.6 | Guardar ajustes e historial | Funciona |
| Kotlin / AGP / Java | 2.4 / 9.1 / 17 | Compilar Android y el puente con MediaPipe | Funciona |

**MediaPipe.** Encuentra hasta dos manos y devuelve 21 puntos (x, y, z) de cada una. La integración está escrita en Kotlin: Flutter le manda cada imagen por un `MethodChannel` llamado `sena_voz/hand_landmarker`. Usa la GPU y, si no está disponible, la CPU.

**LSTM.** Una seña es un movimiento, por eso la red recibe 30 frames seguidos (cerca de un segundo) y no una sola foto. Se entrena en la PC con Keras y se exporta a TFLite. En el celular corre en un isolate aparte para no trabar la pantalla.

**Voz.** Usa el motor de voz del teléfono. Funciona sin internet si la voz en español está descargada.

**provider y get_it.** Todas las clases se crean en `core/di/injection_container.dart`. Las pantallas reciben sus controladores con provider.

## Cómo funciona

```
cámara -> MediaPipe -> normalización (126 números) -> últimos 30 frames -> LSTM -> suavizado -> texto y voz
```

1. La cámara entrega una imagen. Si ya hay dos en proceso, se descarta para no acumular retraso.
2. `HandLandmarkerChannel.kt` la gira, la espeja si es la cámara frontal y le pasa el resultado a MediaPipe.
3. `KeypointNormalizer` convierte las manos en 126 números que no dependen de dónde está la mano ni de qué tan lejos está.
4. Se guardan los últimos 30 frames. La ventana se va deslizando y no se vacía entre palabras.
5. Cada 2 frames la LSTM calcula la probabilidad de cada seña.
6. Una seña se acepta si sale 2 veces seguidas con la confianza mínima (80 % por defecto). No se repite hasta que cambie la seña o las manos salgan de cuadro.
7. La palabra se agrega a la frase y, si la voz automática está activada, se dice.

Los puntos de la mano se dibujan a la velocidad de la pantalla. Entre una detección y otra se mueven suavemente hacia la nueva posición, por eso no se ven a saltos (`hand_landmarks_painter.dart`).

## Instalación

Hace falta:

- Flutter con Dart 3.13.5 o superior
- Android SDK
- Java 17
- Un celular con Android 8.0 (API 26) o superior y la depuración USB activada

```bash
git clone https://github.com/AngelSky2/SICOM.git
cd SICOM/app
flutter config --jdk-dir /usr/lib/jvm/java-17-openjdk   # solo la primera vez
flutter pub get
flutter run
```

La ruta de Java es la de Arch Linux; en otro sistema hay que cambiarla. La primera compilación tarda bastante.

El modelo entrenado viene en el repositorio, así que no hace falta entrenar para usar la app. Si se cambia código Kotlin, el modelo o los videos, hay que cerrar la app con `q` y volver a ejecutar `flutter run`.

Para activar la depuración USB en un Tecno: en Ajustes > Mi teléfono, tocar 7 veces el número de compilación. Después, en Ajustes > Sistema > Opciones de desarrollador, activar Depuración USB y, si aparece, Instalar vía USB.

## Entrenar el modelo

Los scripts se usan con Python 3.11. En Arch, que trae una versión más nueva, se puede instalar con `uv`:

```bash
sudo pacman -S uv
cd ml
uv venv --python 3.11 .venv
source .venv/bin/activate
uv pip install -r requirements.txt
```

El entorno se activa una vez por terminal con `source .venv/bin/activate`. Con el entorno activo:

```bash
python src/collect_data.py --action hola gracias   # grabar
python src/train_lstm.py                           # entrenar
python src/realtime_test.py                        # probar con la webcam (opcional)
python src/export_tflite.py --copy-to-app          # exportar y copiar a la app
```

- Las grabaciones no se suben al repositorio. Quien lo clone y quiera reentrenar tiene que grabar las suyas.
- Se entrena con todas las carpetas de `ml/data/` que tengan grabaciones. Hacen falta al menos 2 señas y 5 grabaciones de cada una; lo recomendable son 30 o 40.
- Se puede grabar cualquier palabra: `python src/collect_data.py --action "buenos dias"`. El nombre es el texto que la app muestra y dice.
- Por defecto se graban 40 secuencias por seña. Las nuevas se agregan a las que ya existen. Con `q` se sale.
- Conviene grabar con distinta luz, fondo y distancia, y con varias personas.
- El diccionario no se actualiza solo. Para agregar una seña hay que editar `dictionary_local_datasource.dart` y poner su video en `app/assets/videos/`.

La red es `LSTM(64)`, `LSTM(128)`, `Dense(64)` y una salida softmax con tantas neuronas como señas, con dropout de 0.3 después de cada LSTM. Se entrena con Adam hasta 200 épocas y se detiene antes si deja de mejorar.

## Estructura del proyecto

```
app/                     App Flutter
  android/               Código Kotlin y hand_landmarker.task
  assets/models/         sign_lstm.tflite y labels.txt
  assets/videos/         Videos del diccionario
  lib/
    core/                Constantes, rutas, temas, cámara e inyección de dependencias
    shared/              Widgets reutilizables
    features/
      splash/            Pantalla de carga
      home/              Menú principal
      recognition/       Traductor
      dictionary/        Diccionario
      history/           Historial (hasta 200 frases)
      settings/          Ajustes
      tts/               Voz
ml/                      Entrenamiento en Python
  data/                  Grabaciones (no se suben al repositorio)
  models/                Modelo en Keras y TFLite, y sus etiquetas
  src/
    config.py            Parámetros
    keypoints.py         Puntos y normalización
    collect_data.py      Grabar
    train_lstm.py        Entrenar
    realtime_test.py     Probar en la PC
    export_tflite.py     Exportar
docs/                    Arquitectura y detalle de los datos
```

La app sigue Clean Architecture. Las funcionalidades se reparten en estas capas, según lo que necesite cada una:

- `domain`: entidades, interfaces y casos de uso.
- `data`: implementaciones que usan MediaPipe, TFLite, la voz o el almacenamiento.
- `presentation`: pantallas, widgets y controladores.

Los errores de cámara, modelo y voz se devuelven como `Result` (`Success` o `Error`). Hay más detalle en [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Datos de entrada del modelo

La app tiene que calcular los mismos números que se usaron al entrenar. El detalle está en [docs/FEATURE_SPEC.md](docs/FEATURE_SPEC.md).

- Entrada: `float32[1, 30, 126]`. Salida: una probabilidad por seña.
- Cada frame tiene 63 números de la mano izquierda y 63 de la derecha. Si falta una mano, van ceros.
- En cada mano, x y z se multiplican por el ancho/alto de la imagen, se resta la muñeca y se divide entre el mayor valor absoluto de x e y. Así la mano tiene la misma forma en la webcam horizontal y en el celular vertical.
- La imagen se espeja al grabar y con la cámara frontal del celular.
- MediaPipe Tasks (Android) nombra la mano izquierda y la derecha al revés que la versión de Python que usa `ml/`. Por eso `HandLandmarkerChannel.kt` invierte la etiqueta.

`SEQUENCE_LENGTH` y `NUM_FEATURES` de `ml/src/config.py` deben coincidir con `sequenceLength` y `numFeatures` de `ml_constants.dart`.

## Configuración

En `app/lib/core/constants/app_constants.dart`:

| Constante | Valor | Qué hace |
|---|---|---|
| `useMediaPipe` | `true` | Con `false` usa una mano simulada |
| `hasTrainedModel` | `true` | Con `false` no carga el modelo |
| `demoPredictions` | `false` | Con `true`, y sin modelo, muestra palabras de prueba |
| `defaultConfidenceThreshold` | `0.80` | Confianza mínima inicial |
| `defaultTtsLanguage` | `es-MX` | Idioma inicial de la voz |

En `ml_constants.dart` están `inferenceStride = 2` (cada cuántos frames corre el modelo) y `stabilityWindow = 2` (cuántas veces seguidas debe salir una seña).

Desde los ajustes de la app se cambian el tema, el idioma, la velocidad y el tono de la voz, la voz automática, los puntos de la mano y la confianza mínima.

## Problemas comunes

| Problema | Solución |
|---|---|
| `No supported devices connected` | Conectar el celular con depuración USB y revisar `adb devices` |
| `adb devices` sale vacío o dice `no permissions` (Linux) | Instalar `android-udev` (Arch) y reconectar el cable |
| Error de `jlink` con una versión nueva de Java | Configurar Java 17 y ejecutar `./gradlew --stop` en `app/android` |
| `Gradle build daemon disappeared` | Falta RAM: cerrar otros programas mientras compila |
| `ModuleNotFoundError: No module named 'cv2'` | Activar el entorno con `source .venv/bin/activate` |
| `Cada seña necesita al menos 5 grabaciones` | Grabar más de esa seña o quitar su carpeta de `ml/data/` |
| La app no reconoce una seña nueva | Entrenar, exportar con `--copy-to-app` y volver a ejecutar `flutter run` |
| Un video del diccionario no aparece | Ejecutar `flutter pub get` y volver a compilar con `flutter run` |

## Pendiente

- Agregar "apruébenos por favor" al diccionario, con su video.
- Agregar una clase `nada` (manos quietas) para reducir errores.
- Medir la precisión en el celular.
- Escribir la parte nativa de MediaPipe para iOS.
- Agregar más señas.
