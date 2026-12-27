swaybg -c "$(cat "$HOME/.config/base00")" &
systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
systemctl --user start waybar.service
swayidle -w timeout 300 'systemctl suspend' before-sleep \
    'waylock -fork-on-lock -init-color 0x000000 -input-color 0xFFFFFF -input-alt-color 0xFFFFFF' &
low-battery-warning &
systemd-run --user --unit=wlsunset-auto --collect wlsunset -l 39.56939 -L 2.65024 -t 5500 -T 6500
rm -f "$HOME/.local/share/rofi/rofi_calc_history"
rm -f "$HOME/ly-session.log"
