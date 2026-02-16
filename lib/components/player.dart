// ========================================
// IMPORTACIONES
// ========================================

import 'package:flame/components.dart';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../game/carrera_shone_game.dart';
// ========================================
// CLASE PLAYER
// ========================================

/// Personaje del jugador que se mueve entre carriles
class Player extends SpriteComponent with HasGameReference<CarreraShonenGame> {
  /// Carril actual (0, 1, o 2)
  int carrilActual;

  /// Carril objetivo (hacia donde se está moviendo)
  int targetLane;

  /// Tamaño del jugador
  static const double playerWidth = 80.0;
  static const double playerHeight = 80.0;

  /// Posición Y fija (en la parte inferior de la pantalla)
  static const double playerY = 600.0;

  /// Velocidad de interpolación (0.0 = lento, 1.0 = instantáneo)
  static const double lerpSpeed = 0.15;

  /// Posición X objetivo (calculada según el carril)
  late double targetX;

  /// ¿El jugador está en movimiento?
  bool isMoving = false;

  // ============================================
  // CONSTRUCTOR
  // ============================================

  Player({this.carrilActual = 1}) : targetLane = 1 {
    // Prioridad de renderizado (encima del fondo)
    priority = 10;
  }

  // ============================================
  // CARGAR SPRITE
  // ============================================

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await Sprite.load('player/player.png');

    // Establecer tamaño
    size = Vector2(playerWidth, playerHeight);

    // Anclar desde el centro
    anchor = Anchor.center;

    // Calcular posición inicial
    double initialX = _obtenerPosicionXDelCarril(carrilActual);
    targetX = initialX;

    // Posicionar en la pantalla
    position = Vector2(initialX, game.size.y - 120);

    debugPrint('🏃 Player creado en carril $carrilActual');
    debugPrint('📍 Posición: ${position.x}, ${position.y}');
  }

  // ============================================
  // ACTUALIZAR (cada frame)
  // ============================================

  @override
  void update(double dt) {
    super.update(dt);

    // Interpolar posición hacia el objetivo (movimiento suave)
    if (isMoving) {
      // Lerp = Linear Interpolation
      position.x = _lerp(position.x, targetX, lerpSpeed);

      // Si ya llegamos cerca del objetivo (diferencia menor a 1 píxel)
      if ((position.x - targetX).abs() < 1.0) {
        position.x = targetX;
        isMoving = false;
        carrilActual = targetLane;

        debugPrint('✅ Player llegó al carril $carrilActual');
      }
    }
  }

  // ============================================
  // MOVER A CARRIL ESPECÍFICO
  // ============================================

  void moveToLane(int lane) {
    // Validar que el carril esté en rango válido
    if (lane < 0 || lane >= CarreraShonenGame.numberOfLanes) {
      debugPrint('Carril inválido: $lane');
      return;
    }

    // Si ya está en ese carril, no hacer nada
    if (lane == carrilActual && !isMoving) {
      debugPrint('ℹPlayer ya está en carril $lane');
      return;
    }

    // Establecer carril objetivo
    targetLane = lane;

    // Calcular nueva posición X
    targetX = _obtenerPosicionXDelCarril(lane);

    // Activar movimiento
    isMoving = true;

    debugPrint('🏃 Player moviéndose al carril $lane');
  }

  // ============================================
  // MOVER RELATIVAMENTE (izquierda/derecha)
  // ============================================

  void move(int direction) {
    int newLane = carrilActual + direction;
    moveToLane(newLane);
  }

  // ============================================
  // CALCULAR POSICIÓN X DE UN CARRIL
  // ============================================

  double _obtenerPosicionXDelCarril(int lane) {
    double laneWidth = game.laneWidth;
    return (lane * laneWidth) + (laneWidth / 2);
  }

  // ============================================
  // INTERPOLACIÓN LINEAL (Lerp)
  // ============================================

  double _lerp(double a, double b, double t) {
    return a + (b - a) * t;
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
  // OBTENER INFO DEL JUGADOR
  // ============================================

  String getDebugInfo() {
    return '''
    Carril actual: $carrilActual
    Carril objetivo: $targetLane
    Posición X: ${position.x.toStringAsFixed(1)}
    Target X: ${targetX.toStringAsFixed(1)}
    En movimiento: $isMoving
    ''';
  }
  // ============================================
  // DETECTAR ROTACIÓN (Adaptar posición del jugador)
  // ============================================

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);

    // 1. Mantener al jugador en la parte inferior de la pantalla
    position.y = size.y - 120;

    // 2. Recalcular el ancho de su carril objetivo
    targetX = _obtenerPosicionXDelCarril(targetLane);

    // 3. Acomodarlo en su nuevo carril si estaba quieto
    if (!isMoving) {
      position.x = targetX;
    }
  }
}
