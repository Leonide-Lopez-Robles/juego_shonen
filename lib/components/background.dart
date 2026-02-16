import 'package:flame/components.dart';
import '../game/carrera_shone_game.dart';

/// Fondo que se desplaza infinitamente hacia abajo
class Background extends SpriteComponent
    with HasGameReference<CarreraShonenGame> {
  // Usamos SpriteComponent para poder cargar una imagen de fondo
  double scrollSpeed =
      200.0; // Velocidad de desplazamiento (ajustable desde el juego)
  late SpriteComponent background2;

  Background() {
    priority = 0; // Se dibuja al fondo
  }
  // Cargar el sprite y configurar el tamaño en onLoad
  @override
  Future<void> onLoad() async {
    // onload es un metodo asíncrono, por eso el Future
    // 1. Cargar el sprite real (asegúrate de que la ruta coincida con tus assets)
    sprite = await Sprite.load('background/road.png');

    // 2. Ajustar tamaño a pantalla completa
    size = game.size.clone();

    // 3. Posición inicial
    anchor = Anchor.topLeft;
    position = Vector2(0, 0);

    // 4. Crear el segundo fondo para el loop
    _createSecondBackground();
  }

  // ============================================
  // CREAR SEGUNDO FONDO
  // ============================================

  void _createSecondBackground() {
    // Creamos el segundo fondo usando exactamente el mismo sprite y tamaño
    background2 = SpriteComponent(
      sprite: sprite,
      size: size.clone(),
      anchor: Anchor.topLeft,
      position: Vector2(
        0,
        -size.y,
      ), // Lo colocamos exactamente arriba del primero
      priority: 0,
    );

    // Lo agregamos al juego
    game.add(background2);
  }

  // ACTUALIZAR (cada frame)

  @override
  void update(double dt) {
    super.update(dt);

    // Sincronizar velocidad con el juego (
    scrollSpeed = game.gameSpeed;

    // Mover ambos fondos hacia abajo
    position.y += scrollSpeed * dt;
    background2.position.y += scrollSpeed * dt;

    // SCROLL INFINITO: Reposicionar cuando sale de pantalla

    // Si el fondo principal salió por abajo
    if (position.y >= size.y) {
      // Lo subimos justo arriba del fondo 2
      position.y = background2.position.y - size.y;
    }

    // Si el fondo secundario salió por abajo
    if (background2.position.y >= size.y) {
      // Lo subimos justo arriba del fondo principal
      background2.position.y = position.y - size.y;
    }
  }

  @override
  void onRemove() {
    background2.removeFromParent();
    super.onRemove();
  }

  //adapatar la posición del fondo al reiniciar el juego
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);

    // Actualizar el tamaño del fondo principal
    this.size = size.clone();

    if (isLoaded) {
      background2.size = size.clone();

      // Evaluar que fondo está más arriba para mantener la continuidad
      if (position.y < background2.position.y) {
        // El fondo principal está arriba, background2 debe ir abajo
        background2.position.y = position.y + size.y;
      } else {
        // El fondo principal está abajo, background2 debe ir arriba
        background2.position.y = position.y - size.y;
      }
    }
  }

  void resetPosition() {
    position = Vector2(0, 0);
    if (isLoaded) {
      background2.position = Vector2(0, -size.y);
    }
  }
}
