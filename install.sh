#!/usr/bin/env bash
set -euo pipefail

REPO_SLUG="vex-ru/borlandC-install"
ARCHIVE_URL="https://github.com/${REPO_SLUG}/archive/refs/heads/main.tar.gz"
INSTALL_DIR="/opt/borlandc"

_CLEANUP_DIR=""
cleanup() {
  if [ -n "${_CLEANUP_DIR:-}" ] && [ -d "$_CLEANUP_DIR" ]; then
    rm -rf "$_CLEANUP_DIR"
  fi
}
trap cleanup EXIT

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info() { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()   { echo -e "${GREEN}[OK]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()  { echo -e "${RED}[ERR]${NC} $*" >&2; }

run_root() {
  if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    err "Требуются права суперпользователя (root / sudo)."
    exit 1
  fi
}

usage() {
  cat <<EOF
Установщик Borland C++ IDE (DOSBox) — https://github.com/${REPO_SLUG}

Использование:
  bash install.sh [опции]

Опции:
  --uninstall   Удалить системные файлы Borland C++ (сохраняя ваши программы в ~/BorlandC)
  --purge       Удалить Borland C++ полностью, включая ~/BorlandC
  -h, --help    Показать эту справку
EOF
}

uninstall_borland() {
  local purge="${1:-false}"
  info "Удаление Borland C++..."

  run_root rm -rf "$INSTALL_DIR" \
    /usr/bin/borlandc \
    /usr/share/applications/borlandc.desktop \
    /usr/share/icons/hicolor/scalable/apps/borlandc.svg

  rm -f "$HOME/Borland.sh" || true

  if [ "$purge" = "true" ]; then
    warn "Удаление пользовательской папки $HOME/BorlandC..."
    rm -rf "$HOME/BorlandC"
  elif [ -d "$HOME/BorlandC" ]; then
    info "Ваши проекты сохранены в $HOME/BorlandC (для полного удаления используйте --purge)."
  fi

  if command -v update-desktop-database >/dev/null 2>&1; then
    run_root update-desktop-database -q /usr/share/applications || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    run_root gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
  fi
  ok "Borland C++ удалён."
}

install_deps() {
  local os_id=""
  if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    os_id="${ID,,}"
  fi

  info "Установка DOSBox и необходимых утилит..."

  # 1. ALT Linux (apt-rpm)
  if [ "$os_id" = "altlinux" ] || { command -v apt-get >/dev/null 2>&1 && command -v rpm >/dev/null 2>&1; }; then
    run_root apt-get update
    run_root apt-get install -y dosbox curl ca-certificates tar gzip desktop-file-utils
    return
  fi

  # 2. Debian / Ubuntu / Zorin OS / Astra Linux / Linux Mint
  if command -v apt-get >/dev/null 2>&1 && command -v dpkg >/dev/null 2>&1; then
    run_root apt-get update
    run_root env DEBIAN_FRONTEND=noninteractive apt-get install -y \
      dosbox curl ca-certificates tar gzip desktop-file-utils
    return
  fi

  # 3. Fedora / РЕД ОС / RHEL / Rocky / AlmaLinux
  if command -v dnf >/dev/null 2>&1; then
    local pkgs=(ca-certificates tar gzip desktop-file-utils)
    command -v curl >/dev/null 2>&1 || pkgs+=(curl)
    if dnf info dosbox >/dev/null 2>&1; then
      pkgs+=(dosbox)
    else
      pkgs+=(dosbox-staging)
    fi
    run_root dnf install -y "${pkgs[@]}"
    return
  fi

  # 4. Arch Linux / Manjaro / EndeavourOS
  if command -v pacman >/dev/null 2>&1; then
    run_root pacman -Sy --noconfirm --needed \
      dosbox curl ca-certificates tar gzip desktop-file-utils
    return
  fi

  err "Не найден поддерживаемый пакетный менеджер (apt-get / dnf / pacman)."
  exit 1
}

install_borland() {
  install_deps

  local script_dir=""
  local src_dir=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]:-}" ]; then
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  fi

  if [ -n "$script_dir" ] && [ -d "$script_dir/BORLANDC" ]; then
    info "Использование локальных файлов из ${script_dir}..."
    src_dir="$script_dir"
  else
    _CLEANUP_DIR=$(mktemp -d /tmp/borlandc-src.XXXXXX)
    info "Скачивание ${REPO_SLUG}..."
    curl -fL --progress-bar --retry 3 "$ARCHIVE_URL" -o "$_CLEANUP_DIR/repo.tar.gz"
    tar -xzf "$_CLEANUP_DIR/repo.tar.gz" -C "$_CLEANUP_DIR"
    src_dir=$(find "$_CLEANUP_DIR" -maxdepth 2 -type d -name 'BORLANDC' -exec dirname {} \; | head -n1 || true)
    if [ -z "$src_dir" ] || [ ! -d "$src_dir/BORLANDC" ]; then
      err "Не удалось найти файлы BORLANDC в скачанном архиве!"
      exit 1
    fi
  fi

  info "Копирование Borland C++ в ${INSTALL_DIR}..."
  run_root rm -rf "$INSTALL_DIR"
  run_root mkdir -p "$INSTALL_DIR"

  for item in BORLANDC CHR DOSBox KeyRus Program config rus_key BorlandC.bat start.sh; do
    if [ -e "$src_dir/$item" ]; then
      run_root cp -a "$src_dir/$item" "$INSTALL_DIR/"
    fi
  done

  # Обновляем захардкоженные пути старого репозитория в start.sh и config/*
  for f in "$INSTALL_DIR/start.sh" "$INSTALL_DIR"/config/*; do
    if [ -f "$f" ]; then
      run_root sed -i 's|BorlandC-Linux|BorlandC|g; s|borlandC-install|BorlandC|g' "$f" || true
    fi
  done
  [ -f "$INSTALL_DIR/start.sh" ] && run_root chmod 0755 "$INSTALL_DIR/start.sh"

  info "Создание команды запуска /usr/bin/borlandc..."
  run_root tee /usr/bin/borlandc >/dev/null <<'EOF'
#!/usr/bin/env bash
set -e

USER_DIR="${BORLANDC_HOME:-$HOME/BorlandC}"
if [ ! -d "$USER_DIR/BORLANDC" ]; then
  mkdir -p "$USER_DIR"
  cp -a /opt/borlandc/. "$USER_DIR/"
  chmod -R u+rwX "$USER_DIR"
fi

if [ -n "${DISPLAY:-}" ] && [ -z "${SDL_VIDEODRIVER:-}" ]; then
  export SDL_VIDEODRIVER=x11
fi

cd "$USER_DIR"
if [ -f "$USER_DIR/start.sh" ]; then
  exec bash "$USER_DIR/start.sh" "$@"
else
  exec dosbox -c "mount c \"$USER_DIR\"" -c "c:" -c "BorlandC.bat"
fi
EOF
  run_root chmod 0755 /usr/bin/borlandc

  # Если пользователь запускает скрипт не от root, сразу обновим системные файлы в его ~/BorlandC (не трогая Program/)
  if [ "${EUID:-$(id -u)}" -ne 0 ] && [ -d "$HOME/BorlandC" ]; then
    for item in BORLANDC CHR DOSBox KeyRus config rus_key BorlandC.bat start.sh; do
      if [ -e "$INSTALL_DIR/$item" ]; then
        cp -a "$INSTALL_DIR/$item" "$HOME/BorlandC/"
      fi
    done
    chmod -R u+rwX "$HOME/BorlandC"
  fi

  info "Установка иконки и ярлыка в меню приложений..."
  run_root mkdir -p /usr/share/icons/hicolor/scalable/apps /usr/share/applications
  run_root tee /usr/share/icons/hicolor/scalable/apps/borlandc.svg >/dev/null <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="10" fill="#001f7a"/>
  <rect x="4" y="4" width="56" height="56" rx="7" fill="none" stroke="#ffd400" stroke-width="2.5"/>
  <text x="32" y="40" font-family="monospace" font-size="22" font-weight="bold" fill="#ffd400" text-anchor="middle">BC++</text>
</svg>
EOF

  run_root tee /usr/share/applications/borlandc.desktop >/dev/null <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Borland C++
Name[ru]=Borland C++ (DOSBox)
Comment=Borland C++ 3.1 IDE in DOSBox
Comment[ru]=Классическая среда программирования Borland C++ (через DOSBox)
Exec=borlandc
Icon=borlandc
Categories=Development;IDE;Education;
Keywords=borland;c;cpp;c++;dosbox;ide;си;
Terminal=false
StartupNotify=true
EOF

  if command -v update-desktop-database >/dev/null 2>&1; then
    run_root update-desktop-database -q /usr/share/applications || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    run_root gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
  fi

  ok "Borland C++ успешно установлен!"
  echo -e "Запуск из терминала: ${GREEN}borlandc${NC} или через меню приложений («Borland C++»)."
  echo -e "Рабочая папка с вашими программами создаётся в ${BLUE}\$HOME/BorlandC${NC}."
}

main() {
  local mode="install"
  local purge="false"

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --uninstall) mode="uninstall" ;;
      --purge)     mode="uninstall"; purge="true" ;;
      -h|--help)   usage; exit 0 ;;
      *) err "Неизвестный аргумент: $1"; usage; exit 1 ;;
    esac
    shift
  done

  case "$mode" in
    uninstall) uninstall_borland "$purge" ;;
    install)   install_borland ;;
  esac
}

main "$@"