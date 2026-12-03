# Factory Campus · Mobile & Web Companion (`factory-mobile`)

Aplicación multiplataforma en **Flutter (Web, Android e iOS)** para el alumnado y equipo de **Factory Campus**, alineada con el contrato REST OpenAPI 3.0.3 de `factory-api`.

## Requisitos

- Flutter 3.x (canal `stable`) y Dart 3.x
- Chrome (opcional, para desarrollo rápido en Flutter Web con hot reload)
- `factory-api` en ejecución local (`http://localhost:8080`)

## Arranque rápido en local

```bash
flutter pub get

# Desarrollo rápido en Chrome con hot reload (puerto CORS permitido por factory-api)
flutter run -d chrome --web-port=8081 --dart-define=API_BASE_URL=http://localhost:8080
```

### Emulador Android / Simulador iOS

- **Android Emulator:** apunta al host local con `--dart-define=API_BASE_URL=http://10.0.2.2:8080`.
- **iOS Simulator:** usa el valor por defecto `http://localhost:8080`.

```bash
# Ejemplo Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Cuentas demo sintéticas (entorno local)

Todas las cuentas de prueba sembradas por `factory-api` comparten la contraseña **`DemoCampus2027!`** y disponen de acceso 1-tap en la pantalla de inicio de sesión:

| Acceso 1-tap | Correo electrónico | Rol | Escenario principal |
|---|---|---|---|
| **Ana · Alumna** | `ana.test@example.com` | `student` | Progreso 78 % en Go + pedido `ord_002` con cuota #3 programada |
| **Sofía · Certificado 100%** | `sofia.nunez@example.com` | `student` | Curso SQL completado al 100 % con certificado UTF-8 descargable |
| **Nino · Profesor** | `nino.test@example.com` | `instructor` | Gestión y respuesta de tickets de soporte como staff |
| **Elena · Admin** | `admin@factory-campus.example` | `admin` | Vista global de pedidos y reembolso total |

### Pasarela simulada en checkout

- `tok_ok` — Pago aprobado (activa matrícula y genera factura simplificada).
- `tok_decline` — Pago rechazado (`HTTP 402 payment_declined`).
- Cupones demo: `CAMPUS20` (20 %), `BIENVENIDA50` (50,00 €), `VERANO2025` (caducado), `LANZAMIENTO10` (agotado).

## Arquitectura del código

```text
lib/
├── core/
│   ├── config/      # API_BASE_URL (--dart-define) y accesos demo
│   ├── money/       # Dart puro (0 imports de Flutter): int céntimos, formato es-ES, descuentos, +5% cuotas, IVA 21%
│   ├── api/         # Cliente HTTP tipado, Bearer + refresh automático, ApiException y modelos OpenAPI
│   ├── theme/       # Material 3 Design System (paleta, tipografía tabular y badges semánticos)
│   └── widgets/     # StatusBadge, MoneyText, MarkdownContent y vistas de estado
└── features/
    ├── auth/        # Login (1-tap demo), registro y persistencia de sesión
    ├── shell/       # Navegación responsive (NavigationBar < 720px / NavigationRail >= 720px)
    ├── catalog/     # Catálogo, filtros, detalle de curso y checkout in-app
    ├── learning/    # Mis cursos, reproductor Markdown, progreso en vivo y certificado UTF-8
    ├── orders/      # Historial, detalle de cuotas, pago de cuota programada y visor de factura .txt
    ├── support/     # Tickets de soporte, creación y conversación con staff
    └── profile/     # Perfil del estudiante, resumen de sesión y cierre de sesión
```

### Invariante monetaria

Todos los importes monetarios viajan, se almacenan y se calculan estrictamente en **céntimos enteros (`int`)** en `lib/core/money/` y `lib/core/api/models/`. Nunca se usa `double` para representar importes en EUR.

## Verificación y tests

Todos los tests se ejecutan de forma headless en `ubuntu-latest` sin emulador ni red externa:

```bash
flutter pub get
flutter analyze
flutter test
flutter build web
```
