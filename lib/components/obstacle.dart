// ========================================
// IMPORTACIONES
// ========================================

import 'package:flame/components.dart';
import 'dart:ui';
import '../game/carrera_shone_game.dart';
import 'package:flutter/foundation.dart';
// ========================================
// CLASE OBSTACLE
// ========================================

/// Obstáculo que el jugador debe esquivar
class Obstacle extends SpriteComponent
    with HasGameReference<CarreraShonenGame> {
  // ============================================
  // PROPIEDADES
  // ============================================

  /// Carril en el que aparece (0, 1, o 2)
  final int lane;

  /// Tipo de obstáculo ('car', 'barrier', etc.)
  final String type;

  /// Velocidad de movimiento (píxeles por segundo)
  double speed;

  /// Tamaño del obstáculo
  static const double obstacleWidth = 80.0;
  static const double obstacleHeight = 80.0;

  /// ¿Ya fue procesada la colisión con este obstáculo?
  bool hasCollided = false;

  // ============================================
  // CONSTRUCTOR
  // ============================================

  Obstacle({required this.lane, required this.type, required this.speed}) {
    // Prioridad de renderizado (encima del fondo, debajo del player)
    priority = 5;
  }

  // ============================================
  // CARGAR SPRITE
  // ============================================
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Cargar sprite según el tipo
    if (type == 'car') {
      sprite = await Sprite.load('obstacles/car.png');
    } else if (type == 'barrier') {
      sprite = await Sprite.load('obstacles/barrier.png');
    }

    // Establecer tamaño
    size = Vector2(obstacleWidth, obstacleHeight);

    // Anclar desde el centro
    anchor = Anchor.center;

    // Posicionar en el carril correspondiente
    _positionInLane();

    debugPrint(
      '🚗 Obstáculo creado: tipo=$type, carril=$lane, Y=${position.y}',
    );
  }

  // ============================================
  // POSICIONAR EN CARRIL
  // ============================================

  void _positionInLane() {
    // Calcular posición X según el carril
    double laneWidth = game.laneWidth;
    double x = (lane * laneWidth) + (laneWidth / 2);

    // Posición Y: arriba de la pantalla (fuera de vista)
    double y = -100;

    position = Vector2(x, y);

    debugPrint('📍 Obstáculo posicionado en X=$x, Y=$y');
  }

  // ============================================
  // ACTUALIZAR (cada frame)
  // ============================================

  @override
  void update(double dt) {
    super.update(dt);

    // Mover hacia abajo
    position.y += speed * dt;

    // Si salió de la pantalla (parte inferior)
    if (position.y > game.size.y + 100) {
      _removeObstacle();
    }
  }

  // ============================================
  // REMOVER OBSTÁCULO
  // ============================================

  void _removeObstacle() {
    removeFromParent();
    debugPrint('🗑️ Obstáculo eliminado (salió de pantalla)');
  }

  // ============================================
  // OBTENER RECTÁNGULO DE COLISIÓN
  // ============================================

  Rect getCollisionRect() {
    // Reducir área de colisión para gameplay más justo
    double collisionWidth = size.x * 0.7;
    double collisionHeight = size.y * 0.7;

    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: collisionWidth,
      height: collisionHeight,
    );
  }

  // ============================================
  // VERIFICAR COLISIÓN CON JUGADOR
  // ============================================

  bool checkCollisionWithPlayer() {
    // Si ya colisionó, no verificar de nuevo
    if (hasCollided) return false;

    // Obtener rectángulos de colisión
    Rect obstacleRect = getCollisionRect();
    Rect playerRect = game.player.getCollisionRect();

    // Verificar si se superponen
    bool collides = obstacleRect.overlaps(playerRect); //
    if (collides) {
      hasCollided = true;
      debugPrint('💥 ¡COLISIÓN! Obstáculo vs Player');
    }

    return collides;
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

  // ============================================
  // DEBUG: RENDERIZAR ÁREA DE COLISIÓN
  // ============================================
}
