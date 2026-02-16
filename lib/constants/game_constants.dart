// ========================================
// CONSTANTES Y ESTILOS DEL JUEGO
// ========================================

import 'package:flutter/material.dart';

/// Constantes de dimensiones y espaciados del juego
class GameDimensions {
  // Dimensiones de menús
  static const double mainMenuWidth = 300.0;
  static const double mainMenuHeight = 280.0;
  static const double pauseMenuWidth = 250.0;
  static const double pauseMenuHeight = 200.0;
  static const double gameOverWidth = 300.0;
  static const double gameOverHeight = 250.0;

  // Espaciados
  static const double spacingSmall = 10.0;
  static const double spacingMedium = 15.0;
  static const double spacingLarge = 30.0;
  static const double spacingXL = 40.0;

  // Posiciones de elementos en pantalla
  static const double topBarPadding = 30.0;
  static const double sideBarPadding = 20.0;

  // Radios de borde
  static const double borderRadiusSmall = 10.0;
  static const double borderRadiusLarge = 20.0;

  // Tamaños de elementos
  static const double iconSize = 40.0;
  static const double borderWidthThick = 3.0;
  static const double borderWidthThin = 2.0;
}

/// Colores utilizados en el juego
class GameColors {
  static final Color mainMenuBackground = Colors.blueGrey.shade900.withOpacity(
    0.9,
  );
  static const Color mainMenuBorder = Colors.blueAccent;

  static final Color pauseMenuBackground = Colors.black.withOpacity(0.8);
  static const Color pauseMenuBorder = Colors.white;

  static final Color gameOverBackground = Colors.red.withOpacity(0.9);
  static const Color gameOverBorder = Colors.white;

  static const Color scoreBackground = Colors.black54;

  static const Color primaryButton = Colors.blueAccent;
  static const Color primaryButtonText = Colors.white;

  static const Color secondaryButton = Colors.white;
  static const Color secondaryButtonText = Colors.black;

  static const Color gameOverButton = Colors.white;
  static const Color gameOverButtonText = Colors.red;

  static const Color iconColor = Colors.white;
  static const Color textColor = Colors.white;
}

/// Estilos de texto del juego
class GameTextStyles {
  static const TextStyle title = TextStyle(
    color: GameColors.textColor,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );

  static const TextStyle pauseTitle = TextStyle(
    color: GameColors.textColor,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );

  static const TextStyle gameOverTitle = TextStyle(
    color: GameColors.textColor,
    fontSize: 36,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );

  static const TextStyle button = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle score = TextStyle(
    color: GameColors.textColor,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle scoreValue = TextStyle(
    color: GameColors.textColor,
    fontSize: 24,
    fontWeight: FontWeight.w500,
  );
}

/// Decoraciones de contenedores del juego
class GameDecorations {
  static BoxDecoration mainMenu = BoxDecoration(
    color: GameColors.mainMenuBackground,
    borderRadius: BorderRadius.circular(GameDimensions.borderRadiusLarge),
    border: Border.all(
      color: GameColors.mainMenuBorder,
      width: GameDimensions.borderWidthThick,
    ),
  );

  static BoxDecoration pauseMenu = BoxDecoration(
    color: GameColors.pauseMenuBackground,
    borderRadius: BorderRadius.circular(GameDimensions.borderRadiusLarge),
    border: Border.all(
      color: GameColors.pauseMenuBorder,
      width: GameDimensions.borderWidthThin,
    ),
  );

  static BoxDecoration gameOver = BoxDecoration(
    color: GameColors.gameOverBackground,
    borderRadius: BorderRadius.circular(GameDimensions.borderRadiusLarge),
    border: Border.all(
      color: GameColors.gameOverBorder,
      width: GameDimensions.borderWidthThick,
    ),
  );

  static BoxDecoration scoreContainer = BoxDecoration(
    color: GameColors.scoreBackground,
    borderRadius: BorderRadius.circular(GameDimensions.borderRadiusSmall),
  );
}

/// Paddings utilizados en el juego
class GamePaddings {
  static const EdgeInsets button = EdgeInsets.symmetric(
    horizontal: 40,
    vertical: 15,
  );

  static const EdgeInsets buttonSmall = EdgeInsets.symmetric(
    horizontal: 30,
    vertical: 10,
  );

  static const EdgeInsets scoreContainer = EdgeInsets.all(
    GameDimensions.spacingSmall,
  );
}

/// Textos del juego (para futura internacionalización)
class GameStrings {
  static const String gameTitle = 'CARRERA SHONEN';
  static const String playButton = 'Jugar';
  static const String exitButton = 'Salir';
  static const String pauseTitle = 'PAUSA';
  static const String resumeButton = 'Reanudar';
  static const String gameOverTitle = 'GAME OVER';
  static const String scoreLabel = 'Puntuación';
  static const String restartButton = 'Reiniciar';
  static const String scorePrefix = 'Score: ';
}
