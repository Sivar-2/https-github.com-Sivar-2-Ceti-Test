# CETI-Test 🐆 — Prototipo Funcional Interactiva (Mockup)

¡Bienvenido a **CETI-Test**! Este proyecto es un prototipo interactivo (mockup) de alta fidelidad desarrollado en Flutter, diseñado para demostrar las capacidades reales de la plataforma de negocios y SuperApp **CETI**. 

La aplicación cuenta con una paleta de diseño moderna, arquitectura limpia modularizada, y simula flujos de venta, control de inventario/recetas y lealtad con datos pre-cargados sumamente realistas.

---

## 🎨 Características Destacadas del Mockup

* **🛒 POS de Alta Fidelidad (`pos_screen.dart`)**: Registra pedidos con modos "Para Llevar", "Mesa" y "Delivery". Incluye pasarela interactiva y simulación de cobro.
* **📦 Motor de Costos & Escandallo (`inventory_screen.dart`)**: Desglose exacto de insumos de café, postres y comida rápida. Incluye cálculo de rentabilidad en tiempo real con sistema de alertas para márgenes inferiores al 20%.
* **💬 Central Omnicanal (`inbox_screen.dart`)**: Bandeja de mensajes integrada desde WhatsApp, Instagram, Facebook y TikTok con clientes simulados, respuestas inteligentes gestionadas por IA (`Bot CETI ✦`) y poka-yoke para convertir mensajes a pedidos.
* **🐆 Club de Lealtad (Club Jaguar) (`loyalty_screen.dart`)**: Simulación NFC de registro de visitas con vibración háptica, niveles de cliente (Bronce, Plata, Oro) y overlay interactivo de celebración al subir de nivel (Level Up).
* **📊 Dashboard Analítico (`dashboard_screen.dart`)**: Estadísticas de ventas en tiempo real, registro de actividad reciente de baristas y notificaciones del sistema.
* **🔑 Acceso Ultra Rápido (`login_screen.dart`)**: Diseñado para presentaciones fluidas de cara a inversores o clientes, incluyendo un botón de bypass demo de un solo toque.

---

## 🚀 ¿Cómo Ejecutar el Mockup?

### Requisitos Previos
* Tener instalado el SDK de [Flutter](https://docs.flutter.dev/get-started/install) (versión 3.22 o superior recomendada).
* Editor compatible (VS Code o Android Studio).

### Pasos
1. Clona el repositorio e ingresa al directorio del proyecto:
   ```bash
   git clone https://github.com/Sivar-2/https-github.com-Sivar-2-Ceti-Test.git
   cd Ceti-Test
   ```
2. Resuelve las dependencias locales de Flutter:
   ```bash
   flutter pub get
   ```
3. Ejecuta la aplicación en tu entorno favorito (Móvil, Emulador o Web):
   ```bash
   flutter run -d chrome  # Para probar en navegador Web
   ```

---

## 📐 Estructura del Código

El código está organizado bajo el patrón de arquitectura limpia enfocado en características:
* `lib/core/` — Temas visuales (`AppTheme`), ruteo centralizado (`appRouter`), proveedores de estado global (`CartProvider`, `InventoryProvider`) y modelos de datos compartidos.
* `lib/features/` — Cada módulo de negocio estructurado individualmente con sus pantallas y widgets especializados (POS, Inbox, Loyalty, Dashboard, etc.).

---
*Desarrollado para demostración de concepto y prototipo funcional interactivo.*

