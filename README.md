==========BREAKOUT - VIDEOJUEGO EN ENSAMBLADOR==========

====DESCRIPCIÓN====
Implementación del clásico juego Breakout (similar a Arkanoid) desarrollado completamente en **ensamblador MASM** para sistemas DOS. El juego corre en modo gráfico 320x200 (13h) con manejo de teclado en tiempo real y detección de colisiones.

====CARACTERÍSTICAS====

----Mecánicas de Juego----
- Pelota que rebota en bordes de pantalla
- Plataforma controlada por teclado (A/D o flechas)
- Bloques destructibles organizados en filas
- Detección de colisiones pelota-plataforma
- Detección de colisiones pelota-bloques

----Sistema de Puntuación----
- Contador de bloques destruidos
- Visualización de puntuación en pantalla (centenas, decenas, unidades)
- 128 bloques en total para destruir

----Condiciones de Victoria/Derrota----
- **Derrota**: La pelota toca el borde inferior
- **Victoria**: Todos los bloques son destruidos
- Mensajes finales: "HAS PERDIDO :(" / "HAS GANADO :)"
