# Refuerzo del flujo biometrico ciudadano — 2026-12-20

## Cambio adicional aplicado a la copia local
Se corrigio tambien `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart`.

Antes, el perfil permitia activar el indicador biometrico sin confirmar una autenticacion local durante la activacion. Ahora:
1. La activacion exige una sesion Firebase existente.
2. Se solicita confirmacion biometrica del sistema operativo en ese momento.
3. Si no existe sesion o falla la confirmacion, la opcion queda desactivada y se informa al usuario.
4. Desactivar biometria limpia las claves heredadas.
5. No se guarda ni recupera CI o contraseña para el desbloqueo.

## Validacion
Comprobaciones estaticas del flujo: PASS (import AuthService, instancia, sesion Firebase obligatoria, autenticacion local requerida y retirada de comentario/camino de persistencia de contraseña).
Backend: sintaxis PASS, 19/19 pruebas Node PASS, 10/10 pruebas SQLite PASS.
Flutter analyze/build: SKIP porque Flutter SDK no esta instalado. No se declara validacion de compilacion ni de dispositivos.

## Integridad
- `profile_screen.dart` SHA-256: `41c57a1661534d3dfa1c55ce40006be06049cbd255e5ad7a53568a5de591f2ea`
- `storage_service.dart` SHA-256: `336350b2b0a2cef64514482dea3ce79bcb889e86e8edc073b850cd95b793ce24`
- `auth_service.dart` SHA-256: `2b0c36bf39bad80e92946f30fcd9ac05836980e8c78ac5ac294d323db668927e`

Este cambio esta en el ZIP local actualizado; todavia no esta incorporado como codigo fuente en GitHub.
