# Borland C++ IDE для Linux — установка одной командой

[![Test Install](https://github.com/vex-ru/borlandC-install/actions/workflows/test-install.yml/badge.svg)](https://github.com/vex-ru/borlandC-install/actions/workflows/test-install.yml)
[![Лицензия: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)
![Совместимость](https://img.shields.io/badge/OS-Ubuntu%20%7C%20Zorin%20OS%20%7C%20Astra%20Linux%20%7C%20Fedora%20%7C%20ALT%20%7C%20Arch-brightgreen)

Удобный форк [`ddan9/BorlandC-Linux`](https://github.com/ddan9/BorlandC-Linux) с установкой **одной командой** без ручного клонирования и настройки, поддержкой разных дистрибутивов Linux, ярлыком в меню приложений и безопасным удалением.

> ⚡️ **Установите Borland C++ одной командой в терминале Linux:**
> ```bash
> curl -fsSL https://raw.githubusercontent.com/vex-ru/borlandC-install/main/install.sh | bash
> ```

<p align="center">
  <img src="borland.gif" alt="Borland C++ в работе">
</p>

---

## ✨ Что улучшено по сравнению с оригиналом

- ✅ **Установка одной командой**: не нужно вручную ставить `git` и клонировать репозиторий.
- ✅ **Поддержка разных дистрибутивов**: работает на APT (**Ubuntu 22/24/26, Zorin OS 17/18, Astra Linux 1.7/1.8, Debian**), DNF (**Fedora, РЕД ОС**), APT-RPM (**ALT Linux**) и Pacman (**Arch**).
- ✅ **Изоляция пользовательских файлов**: эталон ставится в `/opt/borlandc`, а при первом запуске каждому пользователю автоматически создаётся личная папка **`~/BorlandC`** (удобно для компьютерных классов).
- ✅ **Меню приложений и команда `borlandc`**: добавлены иконка и `.desktop`-ярлык, плюс корректная работа в сессиях Wayland (`SDL_VIDEODRIVER=x11`).
- ✅ **Безопасное удаление**: `--uninstall` не удаляет ваши исходные коды из `~/BorlandC` (полная очистка — `--purge`).

---

## 🐧 Поддерживаемые операционные системы

| Семейство / Пакетный менеджер | Дистрибутивы | Автотест в CI |
|---|---|---|
| **APT (deb)** | **Ubuntu** 22.04 / 24.04 / 26.04, **Zorin OS** 17 / 18, **Astra Linux** 1.7 / 1.8, Debian, Mint | ✅ Тестируется в Docker |
| **DNF (rpm)** | **Fedora** (`dosbox-staging`), РЕД ОС | ✅ Тестируется в Docker |
| **APT-RPM** | **ALT Linux** | ⚙️ Поддерживается |
| **Pacman** | **Arch Linux**, Manjaro | ⚙️ Поддерживается |

---

## 📦 Установка, запуск и удаление

### Установка
```bash
curl -fsSL https://raw.githubusercontent.com/vex-ru/borlandC-install/main/install.sh | bash
```

### Запуск
- Из меню приложений: **«Borland C++»**
- Из терминала:
  ```bash
  borlandc
  ```

### Удаление
Удалить программу, **сохранив ваши проекты** в `~/BorlandC`:
```bash
curl -fsSL https://raw.githubusercontent.com/vex-ru/borlandC-install/main/install.sh | bash -s -- --uninstall
```

Удалить полностью **вместе с папкой `~/BorlandC`**:
```bash
curl -fsSL https://raw.githubusercontent.com/vex-ru/borlandC-install/main/install.sh | bash -s -- --purge
```

---

## ⌨️ Горячие клавиши DOSBox

| Сочетание клавиш | Действие |
|---|---|
| `Alt + Enter` | Переключить полноэкранный / оконный режим |
| `Ctrl + F10` | Освободить / захватить курсор мыши в окне |
| `Ctrl + F9` | Закрыть DOSBox |

---

## 📜 Лицензия и авторы

- Оригинальная сборка для Linux: [`ddan9/BorlandC-Linux`](https://github.com/ddan9/BorlandC-Linux) (лицензия **GPL-3.0**).
- Borland C++ 3.1 и драйвер кириллицы KeyRus принадлежат их правообладателям; распространяется в образовательных целях.
