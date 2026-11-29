{ ... }:
{
  # hostname/computer name are managed outside this config - setting them here
  # would fight that on every rebuild. "dpebook" is just the flake attr, so
  # rebuild with an explicit `--flake /etc/nixos#dpebook`.
  system.primaryUser = "dash.vallance";

  # tiling WM - closest to hyprland (dwindle layout). config lives in chezmoi
  # (~/.config/omniwm/{settings,init}.luau). needs macOS 26+ on apple silicon.
  homebrew.casks = [ "omniwm" ];

  # omniwm needs "Displays have separate Spaces" on
  system.defaults.spaces.spans-displays = false;
}
