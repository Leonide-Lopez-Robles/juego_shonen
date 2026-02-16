import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flame_audio/flame_audio.dart';
import '../components/background.dart';
import '../components/player.dart';
import '../components/obstacle.dart';
import '../components/coin.dart';

// ========================================
// CLASE PRINCIPAL DEL JUEGO
// ========================================

class CarreraShonenGame extends FlameGame {
  /// Puntuación actual del jugador
  int score = 0;

  /// Notificador de cambios en la puntuación
  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);

  /// Velocidad del juego en píxeles por segundo
  double gameSpeed = 200.0;

  /// Estado actual: 'menu', 'playing', 'paused', 'gameOver'
  String gameState = 'menu';
  bool isRunning = true;

  /// Número de carriles
  static const int numberOfLanes = 3;

  /// Ancho de cada carril (se calcula en onLoad)
  late double laneWidth;

  /// Cada cuántos segundos aparece un obstáculo
  double obstacleSpawnInterval = 2.0;

  /// Acumulador de tiempo para generar obstáculos
  double timeSinceLastObstacle = 0.0;

  /// Cada cuántos segundos aparece una moneda
  double coinSpawnInterval = 3.0;

  /// Acumulador de tiempo para generar monedas
  double timeSinceLastCoin = 0.0;

  // ============================================
  // VARIABLES DE COMPONENTES
  // ============================================

  /// Jugador
  late Player player;

  /// Fondo
  late Background background;

  /// Lista de obstáculos activos
  List<Obstacle> obstacles = [];

  /// Lista de monedas activas
  List<Coin> coins = [];

  /// Generador de números aleatorios
  final Random random = Random();

  /// Carril actual del jugador (0, 1, o 2)
  int currentPlayerLane = 1;

  // ============================================
  // MÉTODO 1: CARGAR ASSETS E INICIALIZAR
  // ============================================

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    laneWidth = size.x / numberOfLanes;

    debugPrint('🎮 Juego cargado - Tamaño: ${size.x} x ${size.y}');
    debugPrint('🛣️ Ancho de carril: $laneWidth');
    await images.load('player/player.png');
    await images.load('obstacles/car.png');
    await images.load('obstacles/barrier.png');
    await images.load('coins/coin.png');
    await images.load('background/road.png');

    // 2. Ahora cargamos el archivo usando solo su nombre
    try {
      await FlameAudio.audioCache.load('coins/levantar.wav');
      debugPrint('✅ Audio levantar.wav precargado con éxito');
    } catch (e) {
      debugPrint('❌ Error al cargar el audio: $e');
    }

    initializeGame();
  }

  // ============================================
  // MÉTODO 2: INICIALIZAR COMPONENTES DEL JUEGO
  // ============================================

  void initializeGame() {
    background = Background();
    add(background);

    player = Player(carrilActual: currentPlayerLane);
    add(player);

    debugPrint('✅ Componentes inicializados');
  }
  // ============================================
  // MÉTODO NUEVO: DETECTAR ROTACIÓN DE PANTALLA
  // ============================================

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);

    // Recalcular el ancho de los carriles según la nueva orientación de la pantalla
    laneWidth = size.x / numberOfLanes;

    debugPrint('📱 Pantalla rotada. Nuevo tamaño: ${size.x} x ${size.y}');
  }

  // ============================================
  // MÉTODO 3: ACTUALIZAR (Game Loop - 60 FPS)
  @override
  void update(double dt) {
    super.update(dt);

    if (gameState != 'playing') {
      return;
    }

    // DIFICULTAD
    gameSpeed += 5 * dt;

    // OBSTÁCULOS
    timeSinceLastObstacle += dt;
    if (timeSinceLastObstacle >= obstacleSpawnInterval) {
      spawnObstacle();
      timeSinceLastObstacle = 0.0;

      if (obstacleSpawnInterval > 0.5) {
        obstacleSpawnInterval -= 0.05;
      }
    }

    // MONEDAS
    timeSinceLastCoin += dt;
    if (timeSinceLastCoin >= coinSpawnInterval) {
      spawnCoin();
      timeSinceLastCoin = 0.0;
    }

    checkCollisions();
    cleanupOffscreenObjects();
  }

  // ============================================
  // MÉTODO 4: GENERAR OBSTÁCULO
  // ============================================

  void spawnObstacle() {
    int randomLane = random.nextInt(numberOfLanes);
    String obstacleType = random.nextBool() ? 'car' : 'barrier';

    Obstacle obstacle = Obstacle(
      lane: randomLane,
      type: obstacleType,
      speed: gameSpeed,
    );

    add(obstacle);
    obstacles.add(obstacle);
  }

  // ============================================
  // MÉTODO 5: GENERAR MONEDA
  // ============================================

  void spawnCoin() {
    int randomLane = random.nextInt(numberOfLanes);
    Coin coin = Coin(lane: randomLane, speed: gameSpeed, value: 50);

    add(coin);
    coins.add(coin);
  }

  // ============================================
  // MÉTODO 6: VERIFICAR COLISIONES
  // ============================================

  void checkCollisions() {
    for (var obstacle in obstacles) {
      if (obstacle.checkCollisionWithPlayer()) {
        gameOver();
        return;
      }
    }

    for (var coin in coins) {
      if (coin.checkCollectionWithPlayer()) {
        score += coin.value;
        scoreNotifier.value = score;
      }
    }
  }

  // ============================================
  // MÉTODO 7: LIMPIAR OBJETOS FUERA DE PANTALLA
  // ============================================

  void cleanupOffscreenObjects() {
    obstacles.removeWhere((obstacle) {
      if (obstacle.position.y > size.y + 100) {
        obstacle.removeFromParent();
        return true;
      }
      return false;
    });

    coins.removeWhere((coin) {
      if (coin.position.y > size.y + 100 || coin.collected) {
        coin.removeFromParent();
        return true;
      }
      return false;
    });
  }

  // ============================================
  // MÉTODO 8: MOVER JUGADOR
  // ============================================

  void movePlayer(int direction) {
    int newLane = currentPlayerLane + direction;

    if (newLane < 0 || newLane >= numberOfLanes) {
      return;
    }

    currentPlayerLane = newLane;
    player.moveToLane(currentPlayerLane);
  }

  // ============================================
  // MÉTODO 9: MOVER A CARRIL ESPECÍFICO
  // ============================================

  void moveToLane(int lane) {
    if (lane < 0 || lane >= numberOfLanes) {
      return;
    }
    currentPlayerLane = lane;
    player.moveToLane(lane);
  }

  // ============================================
  // MÉTODO 10: CALCULAR POSICIÓN X DE CARRIL
  // ============================================

  double getLaneXPosition(int lane) {
    return (lane * laneWidth) + (laneWidth / 2);
  }

  void startGame() {
    debugPrint('🚀 Iniciando juego...');
    score = 0;
    scoreNotifier.value = 0;
    gameSpeed = 200.0;
    timeSinceLastObstacle = 0.0;
    timeSinceLastCoin = 0.0;
    obstacleSpawnInterval = 2.0;

    gameState = 'playing';
  }

  // ============================================
  // MÉTODO 12: GAME OVER
  // ============================================

  void gameOver() {
    debugPrint('💀 GAME OVER - Puntuación final: $score');

    gameState = 'gameOver';
    isRunning = false;

    pauseEngine();

    overlays.add('GameOver');
    overlays.remove('PauseButton');
    overlays.remove('Score');
  }

  // ============================================
  // MÉTODO 13: PAUSAR JUEGO
  // ============================================

  void pauseGame() {
    if (gameState == 'playing') {
      gameState = 'paused';
      pauseEngine();
      overlays.add('PauseMenu');
      debugPrint('⏸️ Juego pausado');
    }
  }

  // ============================================
  // MÉTODO 14: REANUDAR JUEGO
  // ============================================

  void resumeGame() {
    if (gameState == 'paused') {
      gameState = 'playing';
      resumeEngine();
      overlays.remove('PauseMenu');
      debugPrint('▶️ Juego reanudado');
    }
  }

  // ============================================
  // MÉTODO 15: REINICIAR JUEGO
  // ============================================

  void restartGame() {
    debugPrint('🔄 Reiniciando juego...');

    for (var obstacle in obstacles) {
      obstacle.removeFromParent();
    }
    obstacles.clear();

    for (var coin in coins) {
      coin.removeFromParent();
    }
    coins.clear();

    score = 0;
    scoreNotifier.value = 0;
    gameSpeed = 200.0;
    gameState = 'playing';
    isRunning = true;
    currentPlayerLane = 1;
    timeSinceLastObstacle = 0.0;
    timeSinceLastCoin = 0.0;
    obstacleSpawnInterval = 2.0;
    coinSpawnInterval = 3.0;

    overlays.remove('GameOver');
    overlays.add('PauseButton');
    overlays.add('Score');
    background.resetPosition();
    player.moveToLane(1);

    resumeEngine();
  }

  String getFormattedScore() {
    return score.toString().padLeft(6, '0');
  }

  // ============================================
  // MÉTODO 17: DEBUG - INFO DEL JUEGO
  // ============================================

  void printGameInfo() {
    debugPrint('📊 === INFO DEL JUEGO ===');
    debugPrint('Puntuación: $score');
    debugPrint('Velocidad: $gameSpeed px/s');
    debugPrint('Estado: $gameState');
    debugPrint('Carril jugador: $currentPlayerLane');
    debugPrint('Intervalo obstáculos: ${obstacleSpawnInterval}s');
    debugPrint('Obstáculos activos: ${obstacles.length}');
    debugPrint('Monedas activas: ${coins.length}');
    debugPrint('========================');
  }
}
