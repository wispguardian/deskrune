# Deskrune

Рабочий стол на [Quickshell](https://quickshell.org) + Hyprland в стилистике DELTARUNE: бар в виде панели
партии, меню питания с «Friend», переключатель рабочих столов в виде стены телевизоров, уведомления с выбором
как в диалогах игры и визуализатор звука из слитых палочек с единым белым контуром.


https://github.com/user-attachments/assets/2c8b3b89-1c90-4ef7-ac3d-a5d20ebb0b50

> Неофициальный фанатский проект. Не связан с Тоби Фоксом и Fangamer. Игровые ресурсы (картинки, звуки,
> шрифт, персонажи) принадлежат их авторам и в лицензию кода не входят. Если правообладатель попросит
> их убрать, они будут удалены.

# Дисклеймер

Так как я неумный и глупый, да и банально впадлу, ПРЕДУПРЕЖДАЮ - тут куча ИИ (но не вся работа и на том спасибо я думаю), но всё равно жалуйтесь, постараюсь по возможности исправить...

## Что внутри

| Файл | Что делает |
|---|---|
| `shell.qml` | точка входа: уведомления, IPC, окна на каждом мониторе |
| `Waybar.qml` | нижний бар: HP-панель (заряд батареи), рабочие столы, трей, часы |
| `PowerMenu.qml` | меню питания и настройки (яркость, гамма, переключатели визуализатора) |
| `WorkspaceSwitcher.qml` | стена телевизоров с живыми превью окон |
| `NotificationPopup.qml` | уведомления; если у уведомления есть действия, показывает выбор |
| `Visualizer.qml`, `MergedBars.qml` | визуализатор звука (cava) со слитым контуром |
| `FountainIntro.qml` | анимация фонтана при запуске |
| `AudioManager.qml`, `Settings.qml` | звуки интерфейса и общие переключатели |
| `Config.qml` | **всё, что зависит от твоего железа**: команды питания, устройства яркости |
| `VisualizerSettings.qml` | где показывать визуализатор (лево/право/верх/низ) |

## Зависимости

Обязательные:

- [Quickshell](https://quickshell.org), собранный с поддержкой Hyprland и `hyprland-toplevel-export-v1`
  (нужно для превью окон в переключателе)
- [Hyprland](https://hyprland.org)
- [cava](https://github.com/karlstav/cava) (визуализатор)
- Qt 6 с модулем Multimedia (звуки)
- UPower (процент заряда в баре)
- Шрифты: `Greater Determination Mono` и `Symbols Nerd Font`

Необязательные (включаются в `Config.qml`):

- `brightnessctl`: ползунок яркости ноутбука
- `ddcutil`: ползунок яркости внешнего монитора
- `hyprsunset`: общая гамма

> **Важно:** тема написана под Qt5 (`QtMultimedia 5.15`, `SddmComponents 2.0`). SDDM 0.21 по умолчанию
> использует Qt6, но Qt5-грейтер (`sddm-greeter`) для старых тем в нём остаётся. В Void он ставится вместе с
> `sddm`, в Arch нужен пакет `qt5-declarative`.

## Установка

```sh
git clone https://github.com/wispguardian/deskrune ~/.config/quickshell/deskrune
qs -c deskrune
```

Автозапуск в `hyprland.conf`:

```
exec-once = qs -c deskrune
```

Шрифт `assets/fonts/greater-determination-mono.otf` нужно установить в систему:

```sh
mkdir -p ~/.local/share/fonts
cp ~/.config/quickshell/deskrune/assets/fonts/*.otf ~/.local/share/fonts/
fc-cache -f
```

### Настройка под своё железо

Открой `Config.qml`. Там команды меню питания, имя подсветки ноутбука (`brightnessctl --list`), номер
внешнего монитора для `ddcutil` (`ddcutil detect`) и необязательная кнопка режима питания. Ползунок,
у которого функция выключена, просто не показывается.

### Визуализатор

Пример конфига cava лежит в `config/cava.conf`. Значение `bars` в нём должно совпадать с `barCount` в
`Visualizer.qml` (по умолчанию 150). Где показывать палочки, выбирается в меню питания, пункт
«НАСТРОЙКА», внизу. 

## Горячие клавиши (Hyprland)

Всё управляется через IPC Quickshell:

```
bind = SUPER, Escape, exec, qs -c deskrune ipc call powermenu toggle
bind = SUPER, Tab,    exec, qs -c deskrune ipc call workspaceswitcher toggle

# выбор в уведомлении
bind = SUPER, bracketleft,  exec, qs -c deskrune ipc call notifychoice left
bind = SUPER, bracketright, exec, qs -c deskrune ipc call notifychoice right
bind = SUPER, Return,       exec, qs -c deskrune ipc call notifychoice accept
bind = SUPER, Backspace,    exec, qs -c deskrune ipc call notifychoice cancel
```

Клавиши подбери под себя. Привязки выше только пример.

## Anyrun (запуск приложений)

Для запуска приложений используется [Anyrun](https://github.com/anyrun-org/anyrun), лёгкий лаунчер для
Wayland. Его внешний вид настраивается обычным CSS, поэтому тема Deskrune для него лежит отдельно
в папке `anyrun/`:

```
anyrun/
├── config.ron   # положение окна, список плагинов
└── style.css    # оформление в стиле DELTARUNE
```

### Установка anyrun темы

https://github.com/user-attachments/assets/4c57039e-ea7a-4a9a-8623-f9ce0c557427



Сам Anyrun ставится из репозитория твоего дистрибутива или через `cargo`, подробности в его
[README](https://github.com/anyrun-org/anyrun). Начиная с версии 25.12.0 ему также нужен `anyrun-provider`,
без него лаунчер не работает. Плагины (например, `applications`) лежат в `~/.config/anyrun/plugins/`.

Подключи тему Deskrune ссылками, тогда она будет обновляться вместе с репозиторием:

```sh
mkdir -p ~/.config/anyrun
ln -sf ~/.config/quickshell/deskrune/anyrun/config.ron ~/.config/anyrun/config.ron
ln -sf ~/.config/quickshell/deskrune/anyrun/style.css  ~/.config/anyrun/style.css
```

Если у тебя уже есть свой `~/.config/anyrun/config.ron`, не перезаписывай его, а скопируй из моего файла
только нужное (обычно это положение окна и список плагинов).

Клавиша для запуска в `hyprland.conf`:

```
bind = SUPER, Space, exec, anyrun
```

## Кнопка режима питания (необязательно)

Для процессоров Intel. Включается через `powerModeEnabled: true` в `Config.qml` и требует собственного
скрипта, который принимает `perf` или `save`. Пример `/usr/local/bin/powermode`:

```sh
#!/bin/sh
case "$1" in
  perf) echo active  > /sys/devices/system/cpu/intel_pstate/status ;;
  save) echo passive > /sys/devices/system/cpu/intel_pstate/status ;;
esac
```

```sh
sudo chmod +x /usr/local/bin/powermode
echo '%wheel ALL=(root) NOPASSWD: /usr/local/bin/powermode' | sudo tee /etc/sudoers.d/powermode
```

## SDDM-тема (экран входа)

Тема входа лежит в отдельной папке `sddm-theme/` и к Quickshell отношения не имеет: SDDM запускает её сам.
Чтобы получился полный комплект (экран входа + рабочий стол):

```sh
sudo cp -r sddm-theme /usr/share/sddm/themes/deskrune
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=deskrune\n' | sudo tee /etc/sddm.conf.d/theme.conf
```

Проверить без выхода из сессии:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/deskrune
```

## Лицензия

Код под MIT (см. `LICENSE`). Игровые ресурсы в лицензию не входят.
