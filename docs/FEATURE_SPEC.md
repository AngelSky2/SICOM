# Especificación de features (contrato Python ⇄ Flutter)

El modelo solo funciona si la app genera **exactamente** los mismos números que se usaron para entrenar.
Implementaciones espejo:

- Python: `ml/src/keypoints.py` → `normalize_hand()` / `extract_keypoints()`
- Dart: `app/lib/features/recognition/domain/services/keypoint_normalizer.dart`

## Entrada del modelo

| Dimensión | Valor | Constante |
|-----------|-------|-----------|
| batch | 1 | — |
| frames por secuencia | 30 | `SEQUENCE_LENGTH` / `MlConstants.sequenceLength` |
| features por frame | 126 | `NUM_FEATURES` / `MlConstants.numFeatures` |

Tensor: `float32[1, 30, 126]` → salida `float32[1, N_CLASES]` (softmax).

## Vector por frame (126)

```
[ mano_izquierda (63) | mano_derecha (63) ]
mano = [x0,y0,z0, x1,y1,z1, ..., x20,y20,z20]
```

Por cada mano detectada (`aspect = ancho / alto` de la imagen analizada):
0. `x *= aspect`, `z *= aspect` (MediaPipe normaliza x al ancho e y al alto; así la mano
   tiene la misma forma en una webcam horizontal 640×480 que en un celular vertical)
1. `rel = p - p[0]` (se resta la muñeca → invariante a la posición)
2. `scale = max(|rel.x|, |rel.y|)` sobre los 21 puntos
3. si `scale > 1e-6`: `rel = rel / scale` (invariante a la distancia de la cámara)

Mano no detectada → 63 ceros.

## Lateralidad (¡ojo!)

MediaPipe etiqueta "Left"/"Right" asumiendo imagen **espejada** (selfie).
En `collect_data.py` se hace `cv2.flip(frame, 1)` antes de procesar.
En el móvil, el lado nativo entrega la imagen de la cámara frontal **también espejada**.

**MediaPipe Tasks (Android) etiqueta al revés que `mp.solutions.hands` (Python)** sobre la
misma imagen (verificado con `woman_hands.jpg`): donde Python dice "Left", Tasks dice "Right".
Por eso `HandLandmarkerChannel.kt` invierte la etiqueta antes de enviarla a Dart. Sin esto,
cada mano cae en el casillero equivocado y el modelo predice casi al azar.

## Etiquetas

`labels.txt`, una por línea, en el mismo orden que `ACTIONS` en `ml/src/config.py`.
