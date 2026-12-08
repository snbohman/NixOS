{ pkgs, ... }:
let
  browser = "firefox";
  terminal = "ghostty";

  mcsrBindToggle = pkgs.writeShellScriptBin "mcsr-bind-toggle" ''
    set -euo pipefail
  
    runtimeDir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    instance="''${HYPRLAND_INSTANCE_SIGNATURE:-default}"
    state="$runtimeDir/mcsr-bindings-disabled-$instance"
  
    # All SUPER bindings to disable.
    # SUPER + 1-0 are deliberately excluded.
    unbinds=(
      "SUPER SHIFT, K"
      "SUPER SHIFT, U"
      "SUPER, F1"
      "SUPER, Return"
      "SUPER SHIFT, Return"
      "SUPER, B"
      "SUPER, Q"
      "SUPER, F"
      "SUPER SHIFT, F"
      "SUPER, Space"
      "SUPER, D"
      "SUPER SHIFT, D"
      "SUPER SHIFT, S"
      "SUPER, Escape"
      "SUPER SHIFT, Escape"
      "SUPER, P"
      "SUPER SHIFT, P"
      "SUPER ALT, Print"
      "SUPER, X"
      "SUPER, T"
      "SUPER, E"
      "SUPER SHIFT, B"
      "SUPER, C"
      "SUPER, W"
      "SUPER SHIFT, W"
      "SUPER, N"
      "SUPER, equal"
      "SUPER, left"
      "SUPER, right"
      "SUPER, up"
      "SUPER, down"
      "SUPER, h"
      "SUPER, j"
      "SUPER, k"
      "SUPER, l"
      "SUPER SHIFT, left"
      "SUPER SHIFT, right"
      "SUPER SHIFT, up"
      "SUPER SHIFT, down"
      "SUPER SHIFT, h"
      "SUPER SHIFT, j"
      "SUPER SHIFT, k"
      "SUPER SHIFT, l"
      "SUPER CTRL, left"
      "SUPER CTRL, right"
      "SUPER CTRL, up"
      "SUPER CTRL, down"
      "SUPER CTRL, h"
      "SUPER CTRL, j"
      "SUPER CTRL, k"
      "SUPER CTRL, l"
      "SUPER ALT, left"
      "SUPER ALT, right"
      "SUPER ALT, up"
      "SUPER ALT, down"
      "SUPER ALT, h"
      "SUPER ALT, j"
      "SUPER ALT, k"
      "SUPER ALT, l"
      "SUPER, mouse_down"
      "SUPER, mouse_up"
      "SUPER, V"
      "SUPER, mouse:272"
      "SUPER, mouse:273"
      "ALT, 1"
      "ALT, 2"
      "ALT, 3"
      "ALT, 4"
      "ALT, 5"
      "ALT, 6"
    )
  
    case "''${1:-toggle}" in
      toggle)
        if [[ -e "$state" ]]; then
          rm -f "$state"
          hyprctl reload
          notify-send "MCSR Mode" "Disabled" || true
        else
          batch=""
          for binding in "''${unbinds[@]}"; do
            batch+="keyword unbind $binding ; "
          done

          batch+="keyword binds:scroll_event_delay 0 ; "

          # Alt + scroll up = one k press and release
          batch+="keyword bind ALT, mouse_up, sendkeystate, , k, down, activewindow ; "
          batch+="keyword bind ALT, mouse_up, sendkeystate, , k, up, activewindow ; "

          # Alt + scroll down = one j press and release
          batch+="keyword bind ALT, mouse_down, sendkeystate, , j, down, activewindow ; "
          batch+="keyword bind ALT, mouse_down, sendkeystate, , j, up, activewindow ; "
        

          hyprctl --batch "$batch"
          touch "$state"
          chmod 600 "$state"
          notify-send "MCSR Mode" "Enabled" || true
        fi
        ;;
  
      reset)
        rm -f "$state"
        ;;
  
      *)
        echo "Usage: mcsr-bind-toggle [toggle|reset]" >&2
        exit 2
        ;;
    esac
  '';
in
{
  wayland.windowManager.hyprland = {
    settings = {
      # autostart
      exec-once = [
        # "hash dbus-update-activation-environment 2>/dev/null"
        "dbus-update-activation-environment --all --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
        "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"

        "nm-applet &"
        "poweralertd &"
        "wl-clip-persist --clipboard both &"
        "wl-paste --watch cliphist store &"
        "waybar &"
        "swaync &"
        "hyprctl setcursor Bibata-Modern-Ice 24 &"
        "swww-daemon &"

        "hyprlock"

        "${terminal} --gtk-single-instance=true --quit-after-last-window-closed=false --initial-window=false"
      ];

      exec = [
        "${mcsrBindToggle}/bin/mcsr-bind-toggle reset"
      ]; 

      input = {
        kb_layout = "se, custom_se";
        kb_variant = "";
        kb_options = "";
        numlock_by_default = false;
        repeat_delay = 150;
        follow_mouse = 0;
        float_switch_override_focus = 0;
        mouse_refocus = 0;
        sensitivity = -0.815;
        accel_profile = "flat";
        force_no_accel = false;
        touchpad = {
          natural_scroll = true;
        };
      };

      cursor = {
        inactive_timeout = 3;
      };

      general = {
        "$mainMod" = "SUPER";
        layout = "dwindle";
        gaps_in = 1;
        gaps_out = 1;
        border_size = 1;
        "col.active_border" = "rgb(98971A) rgb(CC241D) 45deg";
        "col.inactive_border" = "0x00000000";
        # border_part_of_window = false;
        no_border_on_floating = false;
      };

      misc = {
        disable_autoreload = true;
        disable_hyprland_logo = true;
        always_follow_on_dnd = true;
        layers_hog_keyboard_focus = true;
        animate_manual_resizes = false;
        enable_swallow = true;
        focus_on_activate = true;
        new_window_takes_over_fullscreen = 2;
        middle_click_paste = false;
      };

      dwindle = {
        force_split = 2;
        special_scale_factor = 1.0;
        split_width_multiplier = 1.0;
        use_active_for_splits = true;
        pseudotile = "yes";
        preserve_split = "yes";
      };

      master = {
        new_status = "master";
        special_scale_factor = 1;
      };

      decoration = {
        rounding = 0;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        fullscreen_opacity = 1.0;

        blur = {
          enabled = true;
          size = 3;
          passes = 2;
          brightness = 1;
          contrast = 1.4;
          ignore_opacity = true;
          noise = 0;
          new_optimizations = true;
          xray = true;
        };

        shadow = {
          enabled = false;

          ignore_window = true;
          offset = "0 2";
          range = 20;
          render_power = 3;
          color = "rgba(00000055)";
        };
      };

      animations = {
        enabled = true;

        bezier = [
          "fluent_decel, 0, 0.2, 0.4, 1"
          "easeOutCirc, 0, 0.55, 0.45, 1"
          "easeOutCubic, 0.33, 1, 0.68, 1"
          "fade_curve, 0, 0.55, 0.45, 1"
        ];

        animation = [
          # name, enable, speed, curve, style

          # Windows
          "windowsIn,   1, 1, easeOutCubic,  popin 20%" # window open
          "windowsOut,  1, 1, fluent_decel,  popin 80%" # window close.
          "windowsMove, 1, 1, fluent_decel, slide" # everything in between, moving, dragging, resizing.

          # Fade
          "fadeIn,      1, 1,   fade_curve" # fade in (open) -> layers and windows
          "fadeOut,     1, 1,   fade_curve" # fade out (close) -> layers and windows
          "fadeSwitch,  1, 1,   easeOutCirc" # fade on changing activewindow and its opacity
          "fadeShadow,  1, 1,  easeOutCirc" # fade on changing activewindow for shadows
          "fadeDim,     1, 1,   fluent_decel" # the easing of the dimming of inactive windows
          # "border,      1, 2.7, easeOutCirc"  # for animating the border's color switch speed
          # "borderangle, 1, 30,  fluent_decel, once" # for animating the border's gradient angle - styles: once (default), loop
          "workspaces,  1, 1,   easeOutCubic, fade" # styles: slide, slidevert, fade, slidefade, slidefadevert
        ];
      };

      binds = {
        movefocus_cycles_fullscreen = true;
      };

      bind = [
        "$mainMod SHIFT, K, exec, hyprctl switchxkblayout by-tech-gaming-keyboard next"
        "$mainMod SHIFT, U, exec, ghostty --title='NixOS Rebuild' --class='nixos-rebuild' -e bash -c '/home/snbohman/.config/nixos/scripts/logs.sh; echo \"\"; echo \"Press any key to close...\"; read -n1'"

        # mcsr
        "CTRL ALT, M, exec, ${mcsrBindToggle}/bin/mcsr-bind-toggle"

        # show keybinds list
        "$mainMod, F1, exec, show-keybinds"

        # keybindings
        "$mainMod, Return, exec, ${terminal} --gtk-single-instance=true"
        "ALT, Return, exec, [float; size 1111 700] ${terminal}"
        "$mainMod SHIFT, Return, exec, [fullscreen] ${terminal}"
        "$mainMod, B, exec, [workspace 1 silent] ${browser}"
        "$mainMod, Q, killactive,"
        "$mainMod, F, fullscreen, 0"
        "$mainMod SHIFT, F, fullscreen, 1"
        "$mainMod, Space, exec, toggle-float"
        "$mainMod, D, exec, rofi -show drun || pkill rofi"
        "$mainMod SHIFT, D, exec, webcord --enable-features=UseOzonePlatform --ozone-platform=wayland"
        "$mainMod SHIFT, S, exec, hyprctl dispatch exec '[workspace 5 silent] SoundWireServer'"
        "$mainMod, Escape, exec, swaylock"
        "ALT, Escape, exec, hyprlock"
        "$mainMod SHIFT, Escape, exec, power-menu"
        "$mainMod, P, pseudo,"
        "$mainMod, X, togglesplit,"
        "$mainMod, T, exec, toggle-oppacity"
        "$mainMod, E, exec, nemo"
        "ALT, E, exec, hyprctl dispatch exec '[float; size 1111 700] nemo'"
        "$mainMod SHIFT, B, exec, toggle-waybar"
        "$mainMod, C ,exec, hyprpicker -a"
        "$mainMod, W,exec, wallpaper-picker"
        "$mainMod SHIFT, W,exec, hyprctl dispatch exec '[float; size 925 615] waypaper'"
        "$mainMod, N, exec, swaync-client -t -sw"
        "CTRL SHIFT, Escape, exec, hyprctl dispatch exec '[workspace 9] missioncenter'"
        "$mainMod, equal, exec, woomer"

        # screenshot
        "$mainMod, P, exec, screenshot --copy"
        "$mainMod SHIFT, P, exec, screenshot --save"
        "$mainMod ALT, Print, exec, screenshot --swappy"

        # switch focus
        "$mainMod, left,  movefocus, l"
        "$mainMod, right, movefocus, r"
        "$mainMod, up,    movefocus, u"
        "$mainMod, down,  movefocus, d"
        "$mainMod, h, movefocus, l"
        "$mainMod, j, movefocus, d"
        "$mainMod, k, movefocus, u"
        "$mainMod, l, movefocus, r"

        "$mainMod, left,  alterzorder, top"
        "$mainMod, right, alterzorder, top"
        "$mainMod, up,    alterzorder, top"
        "$mainMod, down,  alterzorder, top"
        "$mainMod, h, alterzorder, top"
        "$mainMod, j, alterzorder, top"
        "$mainMod, k, alterzorder, top"
        "$mainMod, l, alterzorder, top"

        "CTRL ALT, up, exec, hyprctl dispatch focuswindow floating"
        "CTRL ALT, down, exec, hyprctl dispatch focuswindow tiled"

        # switch workspace
        "$mainMod, 1, workspace, 1"
        "$mainMod, 2, workspace, 2"
        "$mainMod, 3, workspace, 3"
        "$mainMod, 4, workspace, 4"
        "$mainMod, 5, workspace, 5"
        "$mainMod, 6, workspace, 6"
        "$mainMod, 7, workspace, 7"
        "$mainMod, 8, workspace, 8"
        "$mainMod, 9, workspace, 9"
        "$mainMod, 0, workspace, 10"

        # same as above, but switch to the workspace
        "ALT, 1, movetoworkspacesilent, 1" # movetoworkspacesilent
        "ALT, 2, movetoworkspacesilent, 2"
        "ALT, 3, movetoworkspacesilent, 3"
        "ALT, 4, movetoworkspacesilent, 4"
        "ALT, 5, movetoworkspacesilent, 5"
        "ALT, 6, movetoworkspacesilent, 6"
        "ALT, 7, movetoworkspacesilent, 7"
        "ALT, 8, movetoworkspacesilent, 8"
        "ALT, 9, movetoworkspacesilent, 9"
        "ALT, 0, movetoworkspacesilent, 10"
        "ALT, c, movetoworkspace, empty"

        # window control
        "$mainMod SHIFT, left, movewindow, l"
        "$mainMod SHIFT, right, movewindow, r"
        "$mainMod SHIFT, up, movewindow, u"
        "$mainMod SHIFT, down, movewindow, d"
        "$mainMod SHIFT, h, movewindow, l"
        "$mainMod SHIFT, j, movewindow, d"
        "$mainMod SHIFT, k, movewindow, u"
        "$mainMod SHIFT, l, movewindow, r"

        "$mainMod CTRL, left, resizeactive, -80 0"
        "$mainMod CTRL, right, resizeactive, 80 0"
        "$mainMod CTRL, up, resizeactive, 0 -80"
        "$mainMod CTRL, down, resizeactive, 0 80"
        "$mainMod CTRL, h, resizeactive, -80 0"
        "$mainMod CTRL, j, resizeactive, 0 80"
        "$mainMod CTRL, k, resizeactive, 0 -80"
        "$mainMod CTRL, l, resizeactive, 80 0"

        "$mainMod ALT, left, moveactive,  -80 0"
        "$mainMod ALT, right, moveactive, 80 0"
        "$mainMod ALT, up, moveactive, 0 -80"
        "$mainMod ALT, down, moveactive, 0 80"
        "$mainMod ALT, h, moveactive,  -80 0"
        "$mainMod ALT, j, moveactive, 0 80"
        "$mainMod ALT, k, moveactive, 0 -80"
        "$mainMod ALT, l, moveactive, 80 0"

        # media and volume controls
        # ",XF86AudioMute,exec, pamixer -t"
        ",XF86AudioPlay,exec, playerctl play-pause"
        ",XF86AudioNext,exec, playerctl next"
        ",XF86AudioPrev,exec, playerctl previous"
        ",XF86AudioStop,exec, playerctl stop"

        "$mainMod, mouse_down, workspace, e-1"
        "$mainMod, mouse_up, workspace, e+1"

        # clipboard manager
        "$mainMod, V, exec, cliphist list | rofi -dmenu -theme-str 'window {width: 50%;} listview {columns: 1;}' | cliphist decode | wl-copy"
      ];

      # mouse binding
      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];

      # layerrule
      layerrule = [
        "blur, ignore_alpha 0.2, match:namespace waybar"
      ];

      # windowrule
      windowrule = [
        "float, title:^(NixOS Rebuild)$"
        "size 1000 800, title:^(NixOS Rebuild)$"
        "center, title:^(NixOS Rebuild)$"

        "float, title:^(Extension: \\(Bitwarden Password Manager\\) - Bitwarden — Mozilla Firefox)$"
        "size 200 450,title:^(Extension: \\(Bitwarden Password Manager\\) - Bitwarden — Mozilla Firefox)$"
        "move 40 55%,title:^(Extension: \\(Bitwarden Password Manager\\) - Bitwarden — Mozilla Firefox)$"

        "pin,class:^(SshAskpass)$"
        "float,class:^(Viewnior)$"
        "float,class:^(imv)$"
        "float,class:^(mpv)$"
        "tile,class:^(Aseprite)$"
        "float,class:^(Audacious)$"
        "pin,class:^(rofi)$"
        "pin,class:^(waypaper)$"
        "float,title:^(Transmission)$"
        "float,title:^(Volume Control)$"
        "float,title:^(Firefox — Sharing Indicator)$"
        "move 0 0,title:^(Firefox — Sharing Indicator)$"
        "size 700 450,title:^(Volume Control)$"
        "move 40 55%,title:^(Volume Control)$"

        "float, title:^(Picture-in-Picture)$"
        "opacity 1.0 override 1.0 override, title:^(Picture-in-Picture)$"
        "pin, title:^(Picture-in-Picture)$"
        "opacity 1.0 override 1.0 override, title:^(.*imv.*)$"
        "opacity 1.0 override 1.0 override, title:^(.*mpv.*)$"
        "opacity 1.0 override 1.0 override, class:(Aseprite)"
        "opacity 1.0 override 1.0 override, class:(Unity)"
        "opacity 1.0 override 1.0 override, class:(firefox)"
        "opacity 1.0 override 1.0 override, class:(evince)"
        "workspace 1, class:^(${browser})$"
        "workspace 3, class:^(evince)$"
        "workspace 4, class:^(Gimp-2.10)$"
        "workspace 4, class:^(Aseprite)$"
        "workspace 5, class:^(Audacious)$"
        "workspace 5, class:^(Spotify)$"
        "workspace 8, class:^(com.obsproject.Studio)$"
        "workspace 10, class:^(discord)$"
        "workspace 10, class:^(WebCord)$"
        "idleinhibit focus, class:^(mpv)$"
        "idleinhibit fullscreen, class:^(firefox)$"
        "float,class:^(org.gnome.Calculator)$"
        "float,class:^(waypaper)$"
        "float,class:^(zenity)$"
        "size 850 500,class:^(zenity)$"
        "size 725 330,class:^(SoundWireServer)$"
        "float,class:^(org.gnome.FileRoller)$"
        "float,class:^(org.pulseaudio.pavucontrol)$"
        "float,class:^(SoundWireServer)$"
        "float,class:^(.sameboy-wrapped)$"
        "float,class:^(file_progress)$"
        "float,class:^(confirm)$"
        "float,class:^(dialog)$"
        "float,class:^(download)$"
        "float,class:^(notification)$"
        "float,class:^(error)$"
        "float,class:^(confirmreset)$"
        "float,title:^(Open File)$"
        "float,title:^(File Upload)$"
        "float,title:^(branchdialog)$"
        "float,title:^(Confirm to replace files)$"
        "float,title:^(File Operation Progress)$"
        "float,title:^(waywall)$"

        "opacity 0.0 override,class:^(xwaylandvideobridge)$"
        "noanim,class:^(xwaylandvideobridge)$"
        "noinitialfocus,class:^(xwaylandvideobridge)$"
        "maxsize 1 1,class:^(xwaylandvideobridge)$"
        "noblur,class:^(xwaylandvideobridge)$"

        # No gaps when only
        "bordersize 0, floating:0, onworkspace:w[t1]"
        "rounding 0, floating:0, onworkspace:w[t1]"
        "bordersize 0, floating:0, onworkspace:w[tg1]"
        "rounding 0, floating:0, onworkspace:w[tg1]"
        "bordersize 0, floating:0, onworkspace:f[1]"
        "rounding 0, floating:0, onworkspace:f[1]"

        # "maxsize 1111 700, floating: 1"
        # "center, floating: 1"

        # Remove context menu transparency in chromium based apps
        "opaque,class:^()$,title:^()$"
        "noshadow,class:^()$,title:^()$"
        "noblur,class:^()$,title:^()$"
      ];

      # No gaps when only
      workspace = [
        "w[t1], gapsout:0, gapsin:0"
        "w[tg1], gapsout:0, gapsin:0"
        "f[1], gapsout:0, gapsin:0"
      ];

      monitor = [
        "HDMI-A-2,1920x1080@144,0x0,1"
        "DP-4,2560x1440@240,1920x0,1"
      ];

      xwayland = {
        force_zero_scaling = true;
      };
    };
  };
}
