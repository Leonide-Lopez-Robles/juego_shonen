// ========================================
// WIDGETS DE OVERLAYS DEL JUEGO
// ========================================

import 'package:flutter/material.dart';
import '../constants/game_constants.dart';

// ========================================
// MENÚ PRINCIPAL
// ========================================

/// Widget del menú principal que se muestra al iniciar el juego
class MainMenuOverlay extends StatelessWidget {
  final VoidCallback onPlayPressed;
  final VoidCallback onExitPressed;

  const MainMenuOverlay({
    required this.onPlayPressed,
    required this.onExitPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: GameDimensions.mainMenuWidth,
        height: GameDimensions.mainMenuHeight,
        decoration: GameDecorations.mainMenu,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              GameStrings.gameTitle,
              style: GameTextStyles.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: GameDimensions.spacingXL),
            GameButton.primary(
              label: GameStrings.playButton,
              onPressed: onPlayPressed,
            ),
            const SizedBox(height: GameDimensions.spacingMedium),
            GameButton.secondary(
              label: GameStrings.exitButton,
              onPressed: onExitPressed,
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================
// BOTÓN DE PAUSA
// ========================================

/// Widget del botón de pausa que aparece durante el juego
class PauseButtonOverlay extends StatelessWidget {
  final VoidCallback onPressed;

  const PauseButtonOverlay({required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: GameDimensions.topBarPadding,
      right: GameDimensions.sideBarPadding,
      child: IconButton(
        icon: const Icon(
          Icons.pause,
          color: GameColors.iconColor,
          size: GameDimensions.iconSize,
        ),
        onPressed: onPressed,
      ),
    );
  }
}

// ========================================
// MARCADOR DE PUNTUACIÓN
// ========================================

/// Widget que muestra el puntaje actual del jugador
class ScoreOverlay extends StatelessWidget {
  final ValueNotifier<int> scoreNotifier;

  const ScoreOverlay({required this.scoreNotifier, super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: GameDimensions.topBarPadding,
      left: GameDimensions.sideBarPadding,
      child: Container(
        padding: GamePaddings.scoreContainer,
        decoration: GameDecorations.scoreContainer,
        child: ValueListenableBuilder<int>(
          valueListenable: scoreNotifier,
          builder: (context, value, _) {
            return Text(
              '${GameStrings.scorePrefix}$value',
              style: GameTextStyles.score,
            );
          },
        ),
      ),
    );
  }
}

// ========================================
// MENÚ DE PAUSA
// ========================================

/// Widget del menú que aparece cuando el juego está pausado
class PauseMenuOverlay extends StatelessWidget {
  final VoidCallback onResumePressed;

  const PauseMenuOverlay({required this.onResumePressed, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: GameDimensions.pauseMenuWidth,
        height: GameDimensions.pauseMenuHeight,
        decoration: GameDecorations.pauseMenu,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              GameStrings.pauseTitle,
              style: GameTextStyles.pauseTitle,
            ),
            const SizedBox(height: GameDimensions.spacingLarge),
            GameButton.secondary(
              label: GameStrings.resumeButton,
              onPressed: onResumePressed,
              useSmallPadding: true,
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================
// PANTALLA DE GAME OVER
// ========================================

/// Widget que se muestra cuando el jugador pierde
class GameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRestartPressed;

  const GameOverOverlay({
    required this.score,
    required this.onRestartPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: GameDimensions.gameOverWidth,
        height: GameDimensions.gameOverHeight,
        decoration: GameDecorations.gameOver,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              GameStrings.gameOverTitle,
              style: GameTextStyles.gameOverTitle,
            ),
            const SizedBox(height: GameDimensions.spacingSmall),
            Text(
              '${GameStrings.scoreLabel}: $score',
              style: GameTextStyles.scoreValue,
            ),
            const SizedBox(height: GameDimensions.spacingLarge),
            GameButton.gameOver(
              label: GameStrings.restartButton,
              onPressed: onRestartPressed,
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================
// BOTÓN REUTILIZABLE
// ========================================

/// Widget de botón reutilizable con diferentes estilos
class GameButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool useSmallPadding;

  const GameButton({
    required this.label,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    this.useSmallPadding = false,
    super.key,
  });

  /// Constructor para botón primario (azul)
  factory GameButton.primary({
    required String label,
    required VoidCallback onPressed,
  }) {
    return GameButton(
      label: label,
      onPressed: onPressed,
      backgroundColor: GameColors.primaryButton,
      foregroundColor: GameColors.primaryButtonText,
    );
  }

  /// Constructor para botón secundario (blanco)
  factory GameButton.secondary({
    required String label,
    required VoidCallback onPressed,
    bool useSmallPadding = false,
  }) {
    return GameButton(
      label: label,
      onPressed: onPressed,
      backgroundColor: GameColors.secondaryButton,
      foregroundColor: GameColors.secondaryButtonText,
      useSmallPadding: useSmallPadding,
    );
  }

  /// Constructor para botón de game over (blanco con texto rojo)
  factory GameButton.gameOver({
    required String label,
    required VoidCallback onPressed,
  }) {
    return GameButton(
      label: label,
      onPressed: onPressed,
      backgroundColor: GameColors.gameOverButton,
      foregroundColor: GameColors.gameOverButtonText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: useSmallPadding
            ? GamePaddings.buttonSmall
            : GamePaddings.button,
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: useSmallPadding
            ? GameTextStyles.buttonSmall
            : GameTextStyles.button,
      ),
    );
  }
}
