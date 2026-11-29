{ ... }:
{
  # dpebook (macbook)
  networking.hostName = "dpebook";
  networking.computerName = "dpebook";
  system.primaryUser = "dash.vallance";

  # tiling WM - closest to hyprland (dwindle layout). config lives in chezmoi
  # (~/.config/omniwm/{settings,init}.luau). needs macOS 26+ on apple silicon.
  homebrew.casks = [ "omniwm" ];

  # omniwm needs "Displays have separate Spaces" on
  system.defaults.spaces.spans-displays = false;
}
