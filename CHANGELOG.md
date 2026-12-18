# Changelog

All notable changes to this project will be documented in this file. See [commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version) for commit guidelines.

## [1.9.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.8.0...v1.9.0) (2026-12-18)

### Features

* muestra la sesión y la ventana en el título del terminal ([0765c27](https://github.com/x0jonatanfp/tmux-config/commit/0765c2753c71be2f223d616c8feef7d01d3162a2))

## [1.8.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.7.1...v1.8.0) (2026-12-16)

### Features

* **persist:** tras un reinicio también vuelven codex, opencode y pi ([66f6c5a](https://github.com/x0jonatanfp/tmux-config/commit/66f6c5ab9ee25d4a2d7e760ec5c09af8b5cf6f73))

## [1.7.1](https://github.com/x0jonatanfp/tmux-config/compare/v1.7.0...v1.7.1) (2026-12-16)

### Bug Fixes

* **persist:** las sesiones se siguen guardando tras recargar la configuración y sin clientes conectados ([3cca180](https://github.com/x0jonatanfp/tmux-config/commit/3cca18062b2dcdb34ea169932a5fd0b4a504b33d))

## [1.7.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.6.0...v1.7.0) (2026-12-16)

### Features

* **tmux:** un clic en la píldora de la sesión abre un menú para manejar tmux con el ratón ([e0a2e82](https://github.com/x0jonatanfp/tmux-config/commit/e0a2e82e5e88ebe3d8c089255f4e4e406e959722))

## [1.6.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.5.1...v1.6.0) (2026-12-10)

### Features

* el punto rosa sale también con shells o monitores en segundo plano ([9d2e747](https://github.com/x0jonatanfp/tmux-config/commit/9d2e74769ec886dc43567399625200829ab6db5d))
* los selectores de sesiones y ventanas marcan con un punto rosa los agentes que trabajan ([6bc9395](https://github.com/x0jonatanfp/tmux-config/commit/6bc939530a4bec772beade9f9839a32081723c4b))

### Bug Fixes

* el punto de la sesión o ventana actual pasa a blanco en los selectores ([b6ae71a](https://github.com/x0jonatanfp/tmux-config/commit/b6ae71a212084a0e04595c592a1852b4672e5d07))
* el punto rosa vuelve a salir cuando el pie de Claude Code añade avisos ([66bbd2a](https://github.com/x0jonatanfp/tmux-config/commit/66bbd2a5c4baf1678ed27623b0026dd91d716111))
* el punto rosa ya no salta por texto que cita «esc to interrupt» ([9b0d1ba](https://github.com/x0jonatanfp/tmux-config/commit/9b0d1baf5d67db315fc206d484214c4ce21f32a2))
* la barra marca el punto rosa si trabaja cualquier panel de la ventana ([eed602b](https://github.com/x0jonatanfp/tmux-config/commit/eed602b385d5264b32eeb3219e0ead73f4f4fa42))
* **persist:** un reinicio ya no pisa el último guardado con las sesiones a medio cerrar ([8af550b](https://github.com/x0jonatanfp/tmux-config/commit/8af550bf1eaa4d866e3035bab1f4162a52b9f20e))

## [1.5.1](https://github.com/x0jonatanfp/tmux-config/compare/v1.5.0...v1.5.1) (2026-11-29)

### Bug Fixes

* **persist:** tmux vuelve solo tras un reinicio y no pisa el último guardado con uno vacío ([c1dad1a](https://github.com/x0jonatanfp/tmux-config/commit/c1dad1a3774e48d858a118afb378224f49506d9f))

## [1.5.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.4.1...v1.5.0) (2026-11-28)

### Features

* prefix w abre un selector fzf con todas las ventanas de todas las sesiones ([c861071](https://github.com/x0jonatanfp/tmux-config/commit/c86107194d5929e8252a63e9b30d71b62848ba69))

## [1.4.1](https://github.com/x0jonatanfp/tmux-config/compare/v1.4.0...v1.4.1) (2026-11-28)

### Bug Fixes

* **bar:** el punto solo sale con el spinner o el aviso de trabajo del agente ([54f2f05](https://github.com/x0jonatanfp/tmux-config/commit/54f2f057f692635e692c6daa55af7f63475bb50b))

## [1.4.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.3.0...v1.4.0) (2026-11-28)

### Features

* **bar:** marca con un punto rosa la ventana cuyo agente está trabajando ([d513e9a](https://github.com/x0jonatanfp/tmux-config/commit/d513e9ab9ce3b2dce3f4703cc5c27b0ee632c32f))

## [1.3.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.2.0...v1.3.0) (2026-11-24)

### Features

* barra de tmux con pastillas redondeadas y paneles sincronizados ([c1ba5cd](https://github.com/x0jonatanfp/tmux-config/commit/c1ba5cd93442c8d00e2d264dae0db5a06608b3e9))

## [1.2.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.1.0...v1.2.0) (2026-11-24)

### Features

* pasa la paleta al fucsia de la web ([7821e38](https://github.com/x0jonatanfp/tmux-config/commit/7821e38dac64bfdac9643e5e747004289273e2c7)), references [#ff6fb5](https://github.com/x0jonatanfp/tmux-config/issues/ff6fb5) [#ffa6d2](https://github.com/x0jonatanfp/tmux-config/issues/ffa6d2) [#e879f9](https://github.com/x0jonatanfp/tmux-config/issues/e879f9) [#f0abfc](https://github.com/x0jonatanfp/tmux-config/issues/f0abfc) [#ff79c6](https://github.com/x0jonatanfp/tmux-config/issues/ff79c6) [#86198f](https://github.com/x0jonatanfp/tmux-config/issues/86198f)

## [1.1.0](https://github.com/x0jonatanfp/tmux-config/compare/v1.0.0...v1.1.0) (2026-11-23)

### Features

* arranca tmux solo al iniciar sesión y restaura las sesiones ([bd3db8d](https://github.com/x0jonatanfp/tmux-config/commit/bd3db8d05692fcddfa7c7099050181c2b0d04de2))
* relanza claude y freebuff al restaurar las sesiones de tmux ([b59efcf](https://github.com/x0jonatanfp/tmux-config/commit/b59efcf0c4ab64e6b85daf35943eb3ce6d23d59e))

### Bug Fixes

* guarda VERSION sin salto de línea final ([ca171cb](https://github.com/x0jonatanfp/tmux-config/commit/ca171cbc65fba3e24332a552b96357b8296d35e6))
* restaura las sesiones al arrancar tmux con `new -s` ([8209d46](https://github.com/x0jonatanfp/tmux-config/commit/8209d464df7331eb4e77ae18dc820e54960a0941))

## 1.0.0 (2026-11-23)

### Features

* añade install.sh con enlaces simbólicos y plugins fijados ([421567c](https://github.com/x0jonatanfp/tmux-config/commit/421567cc175f7c17c3c7a796b3096c646e90a2d5))
* añade la configuración de tmux y sus scripts de la barra ([ba8844c](https://github.com/x0jonatanfp/tmux-config/commit/ba8844cb384dbff1d7d368feb2d0d505cbad5d42))
