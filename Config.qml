pragma Singleton

import QtQuick
import Quickshell

// ============================================================
// DESKRUNE — CONFIG
// Всё, что зависит от твоего железа и системы, живёт здесь.
// Остальные файлы трогать не нужно.
// ============================================================

Singleton {

    // ========================================================
    //                  КОМАНДЫ МЕНЮ ПИТАНИЯ
    // ========================================================
    // Каждая команда — массив: программа и её аргументы.
    // Работает и с systemd, и с elogind (Void, Artix и т.д.).
    // Если в твоей системе нужно другое, просто замени, например:
    //   cmdSuspend: ["systemctl", "suspend"]
    //   cmdSuspend: ["zzz"]

    property var cmdPoweroff: ["loginctl", "poweroff"]
    property var cmdReboot:   ["loginctl", "reboot"]
    property var cmdLogout:   ["hyprctl", "dispatch", "exit"]
    property var cmdSuspend:  ["loginctl", "suspend"]


    // ========================================================
    //                  ЯРКОСТЬ / ГАММА
    // ========================================================
    // Ползунок не показывается, если соответствующая функция
    // отключена.

    // Подсветка экрана ноутбука (brightnessctl).
    // Имя устройства смотри командой: brightnessctl --list
    // Пустая строка "" отключает ползунок.
    property string laptopBacklightDevice: "intel_backlight"
    property string laptopLabel: "НОУТБУК"

    // Внешний монитор по DDC/CI (ddcutil).
    // Номер дисплея смотри командой: ddcutil detect
    // 0 отключает ползунок.
    property int ddcDisplay: 1
    property string monitorLabel: "МОНИТОР"

    // Общая гамма через hyprsunset (нужен запущенный hyprsunset).
    property bool gammaEnabled: true


    // ========================================================
    //              КНОПКА РЕЖИМА ПИТАНИЯ (WAYBAR)
    // ========================================================
    // Переключатель производительность/экономия для процессоров
    // Intel (intel_pstate). Требует собственный скрипт, который
    // принимает аргумент "perf" или "save" и запускается через
    // sudo без пароля (правило в /etc/sudoers.d/).
    // По умолчанию выключено: без скрипта кнопка бесполезна.
    // 

    property bool powerModeEnabled: false
    property string powerModeScript: "/usr/local/bin/powermode"
}
