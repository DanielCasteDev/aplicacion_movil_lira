# Tests Unitarios - Aplicación Móvil LIRA

Este directorio contiene las pruebas unitarias para la aplicación LIRA desarrollada en Flutter/Dart.

## Estructura de Directorios

```
test/
├── unit/
│   ├── services/
│   │   ├── auth_service_test.dart
│   │   ├── connectivity_service_test.dart
│   │   ├── offline_auth_service_test.dart
│   │   ├── offline_sync_service_test.dart
│   │   └── vocales_service_test.dart
│   └── models/
│       ├── item_vocal_test.dart
│       └── word_challenge_test.dart
├── widget_test.dart (test básico de la app)
└── README.md (este archivo)
```

## Configuración

Las dependencias de testing se encuentran en `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  mockito: ^5.4.4
  build_runner: ^2.4.7
  http_mock_adapter: ^0.6.1
```

## Cómo Ejecutar los Tests

### Todos los tests unitarios
```bash
flutter test test/unit/
```

### Test específico
```bash
flutter test test/unit/services/auth_service_test.dart
```

### Tests con cobertura
```bash
flutter test --coverage
```

### Verificar solo errores de análisis
```bash
flutter analyze
```

## Servicios Testeados

### 1. AuthService
- Guardado y recuperación de tokens
- Gestión de datos de usuario
- Verificación de autenticación
- Generación de headers de autorización
- Obtención de información específica del usuario

### 2. OfflineSyncService
- Inicialización del servicio
- Agregado de acciones pendientes
- Sincronización de datos offline
- Gestión del estado de sincronización
- Persistencia de datos

### 3. ConnectivityService
- Inicialización del servicio
- Verificación de conectividad
- Manejo de cambios de estado
- Gestión del singleton

### 4. OfflineAuthService
- Modo offline/online
- Intento de login offline
- Gestión de intentos de login
- Sincronización de datos
- Estadísticas de uso offline

### 5. VocalesService
- Cálculo de edad
- Recomendación de dificultad
- Guardado de progreso
- Obtención de perfil del niño

## Modelos Testeados

### 1. ItemVocal
- Creación de objetos
- Conversión a/desde JSON
- Niveles de dificultad
- Tipos de items (animal, objeto)

### 2. WordChallenge
- Creación de desafíos
- Obtención por dificultad
- Validación de propiedades
- Verificación de no duplicados

## Cobertura Esperada

Los tests cubren:
- ✅ Servicios principales de autenticación
- ✅ Servicios de sincronización offline
- ✅ Modelos de datos principales
- ✅ Lógica de negocio de juegos
- ✅ Manejo de errores y casos límite

## Notas Importantes

### Singletons
Algunos servicios como `ConnectivityService`, `OfflineSyncService` y `OfflineAuthService` son singletons. Esto puede causar que compartan estado entre tests. Se recomienda:
- Usar `SharedPreferences.setMockInitialValues({})` antes de cada test
- Limpiar SharedPreferences en el `tearDown`
- Usar mocks cuando sea necesario

### Tests que Requieren Conexión
Los tests que interactúan con APIs reales (como en `VocalesService.saveProgress` y `VocalesService.getChildProfile`) fallarán sin credenciales válidas. Esto es esperado y los tests verifican que retornan `null` cuando no hay credenciales.

### Flutter Bindings
Algunos servicios requieren que Flutter esté inicializado (`WidgetsFlutterBinding.ensureInitialized()`). Asegúrate de inicializar el binding en tests que lo necesiten.

## Mejoras Futuras

- [ ] Agregar tests de widgets
- [ ] Implementar tests de integración
- [ ] Mejorar cobertura con mocks
- [ ] Agregar tests de navegación
- [ ] Tests de casos de error completos
- [ ] Tests de performance

## Comandos Útiles

```bash
# Ejecutar un test específico múltiples veces
flutter test test/unit/services/auth_service_test.dart --repeat 5

# Ejecutar tests en modo verbose
flutter test --verbose

# Ver solo los tests que fallan
flutter test --reporter expanded

# Ejecutar tests con coverage y generar reporte HTML
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Recursos

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [Dart Testing Documentation](https://dart.dev/guides/testing)
- [Flutter Mockito](https://pub.dev/packages/mockito)






