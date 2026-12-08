{ inputs, ...}:
{
  imports = [
    "${inputs.evdev-remap}/module.nix"
  ];

  services.evdev-remap = {
    enable = true;
    wm = "hyprland";               # you're on Hyprland
    device = "Your Mouse Name";    # run `evtest` to find it, or omit to auto-detect
    rules = [
      {
        # no windowClass = global rule
        remap = [
          {
            modifier = "alt";
            input = "scroll_up";
            output = "m";
          }
        ];
      }
    ];
  };

}
