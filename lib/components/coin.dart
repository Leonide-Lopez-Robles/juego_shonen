// ========================================
// IMPORTACIONES
// ========================================

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../game/carrera_shone_game.dart';

// ========================================
// CLASE COIN
// ========================================

/// Moneda que el jugador puede recolectar para sumar puntos
class Coin extends SpriteComponent with HasGameReference<CarreraShonenGame> {
  // ============================================
  // PROPIEDADES
  // ============================================

  /// Carril en el que aparece (0, 1, o 2)
  final int lane;

  /// Velocidad de movimiento (píxeles por segundo)
  double speed;

  /// Valor en puntos al recolectar
  final int value;

  /// ¿Ya fue recolectada?
  bool collected = false;

  /// Tamaño de la moneda
  static const double coinWidth = 50.0;
  static const double coinHeight = 50.0;

  // ============================================
  // CONSTRUCTOR
  // ============================================

  Coin({required this.lane, required this.speed, this.value = 50}) {
    // Prioridad de renderizado (encima de obstáculos)
    priority = 6;
  }

  // ============================================
  // CARGAR SPRITE
  // ============================================

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    sprite = await Sprite.load('coins/coin.png');

    // Establecer tamaño
    size = Vector2(coinWidth, coinHeight);

    // Anclar desde el centro
    anchor = Anchor.center;

    // Posicionar en carril
    _positionInLane();

    debugPrint('🪙 Moneda creada: carril=$lane, valor=$value, Y=${position.y}');
  }

  // ============================================
  // CREAR PLACEHOLDER (círculo dorado)
  // ============================================

  // ============================================
  // POSICIONAR EN CARRIL
  // ============================================

  void _positionInLane() {
    // Calcular posición X según el carril
    double laneWidth = game.laneWidth;
    double x = (lane * laneWidth) + (laneWidth / 2);

    // Posición Y: arriba de la pantalla
    double y = -100;

    position = Vector2(x, y);
  }

  // ============================================
  // ACTUALIZAR (cada frame)
  // ============================================

  @override
  void update(double dt) {
    super.update(dt);

    // No actualizar si ya fue recolectada
    if (collected) return;

    // Mover hacia abajo
    position.y += speed * dt;

    // Rotar la moneda (efecto visual)
    angle += 2.0 * dt;

    // Si salió de la pantalla
    if (position.y > game.size.y + 100) {
      _removeCoin();
    }
  }

  // ============================================
  // REMOVER MONEDA
  // ============================================

  void _removeCoin() {
    removeFromParent();
    debugPrint('🗑️ Moneda eliminada (salió de pantalla)');
  }

  // ============================================
  // RECOLECTAR MONEDA
  // ============================================

  void collect() {
    if (collected) return;

    collected = true;

    debugPrint('✨ Moneda recolectada! +$value puntos');

    try {
      FlameAudio.play('levantar.mp3', volume: 3.0);
      debugPrint('🔊 Reproduciendo sonido de moneda');
    } catch (e) {
      debugPrint('❌ Error al reproducir audio: $e');
    }

    // TODO: Efecto visual
    _showCollectEffect();

    // Eliminar del juego
    removeFromParent();
  }

  // ============================================
  // EFECTO VISUAL AL RECOLECTAR MONEDA
  // ============================================

  void _showCollectEffect() {
    // Creamos una secuencia de efectos:
    // Subir un poco, hacerse grande, volverse transparente y luego eliminarse.
    add(
      SequenceEffect([
        // Se mueve hacia arriba (50 píxeles en 0.3 segundos)
        MoveByEffect(Vector2(0, -50), EffectController(duration: 0.3)),
        // Se agranda al doble
        ScaleEffect.by(Vector2.all(1.5), EffectController(duration: 0.3)),
        // Se desvanece (opacidad a 0)
        OpacityEffect.fadeOut(EffectController(duration: 0.3)),
        // Al terminar lo anterior, se elimina del juego automáticamente
        RemoveEffect(),
      ]),
    );
  }
  // ============================================
  // OBTENER RECTÁNGULO DE COLISIÓN
  // ============================================

  Rect getCollisionRect() {
    // Área de colisión más grande (más fácil recolectar)
    double collisionWidth = size.x * 0.9;
    double collisionHeight = size.y * 0.9;

    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: collisionWidth,
      height: collisionHeight,
    );
  }

  // ============================================
  // VERIFICAR RECOLECCIÓN
  // ============================================

  bool checkCollectionWithPlayer() {
    if (collected) return false;

    // Obtener rectángulos
    Rect coinRect = getCollisionRect();
    Rect playerRect = game.player.getCollisionRect();

    // Verificar superposición
    bool overlaps = coinRect.overlaps(playerRect);

    if (overlaps) {
      collect();
      return true;
    }

    return false;
  }

  // ============================================
  // ADAPTAR A LA ROTACIÓN
  // ============================================

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);

    // Recalcular el ancho del carril con el nuevo tamaño de pantalla
    double newLaneWidth = size.x / CarreraShonenGame.numberOfLanes;

    // Reubicar el objeto en el centro exacto de su carril
    position.x = (lane * newLaneWidth) + (newLaneWidth / 2);
  }
}
