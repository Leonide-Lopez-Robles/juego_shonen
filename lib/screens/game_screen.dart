// ========================================
// PANTALLA PRINCIPAL DEL JUEGO
// ========================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../game/carrera_shone_game.dart';
import '../widgets/game_overlays.dart';

/// Pantalla principal del juego que contiene el widget de Flame
/// y gestiona los overlays (menús, pantallas)
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late CarreraShonenGame game;

  @override
  void initState() {
    super.initState();
    game = CarreraShonenGame();
  }

  // ========================================
  // MANEJADORES DE EVENTOS
  // ========================================

  /// Maneja los gestos de deslizamiento horizontal para mover al jugador
  /// DragEndDetails nos da la velocidad del gesto, lo que nos permite determinar la dirección
  void _handleHorizontalDrag(DragEndDetails details) {
    // Solo procesamos el gesto si el juego está activo
    if (game.gameState != 'playing') return;

    if (details.primaryVelocity == null) {
      return;
    } // Protección contra null safety

    final direction = details.primaryVelocity! > 0 ? 1 : -1;
    game.movePlayer(direction);
  }

  /// Inicia el juego removiendo el menú principal y mostrando los controles
  void _startGame() {
    game.overlays.remove('MainMenu');
    game.overlays.addAll(['PauseButton', 'Score']);
    game.startGame();
  }

  /// Cierra el juego (en este caso, simplemente sale de la aplicación)
  void _exitGame() {
    SystemNavigator.pop();
  }

  // ========================================
  // CONSTRUCTORES DE OVERLAYS
  // ========================================

  /// Retorna el mapa de overlays con todos los widgets del juego
  Map<String, Widget Function(BuildContext, CarreraShonenGame)>
  _buildOverlayMap() {
    return {
      'MainMenu': (context, game) =>
          MainMenuOverlay(onPlayPressed: _startGame, onExitPressed: _exitGame),
      'PauseButton': (context, game) =>
          PauseButtonOverlay(onPressed: game.pauseGame),
      'Score': (context, game) =>
          ScoreOverlay(scoreNotifier: game.scoreNotifier),
      'PauseMenu': (context, game) =>
          PauseMenuOverlay(onResumePressed: game.resumeGame),
      'GameOver': (context, game) => GameOverOverlay(
        score: game.score,
        onRestartPressed: game.restartGame,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onHorizontalDragEnd: _handleHorizontalDrag,
          child: GameWidget(
            game: game,
            overlayBuilderMap: _buildOverlayMap(),
            initialActiveOverlays: const ['MainMenu'],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
