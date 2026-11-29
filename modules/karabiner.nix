# Karabiner-Elements: make Ctrl behave like it does on Linux.
#
# Outside terminals, Ctrl+<key> is sent as Cmd+<key>, so Ctrl+C/V/T/W/F/etc.
# do what they do on Linux. Cmd itself is left alone (Cmd+Tab, Cmd+Space and
# so on still work), and it gives you a real Ctrl if an app ever needs one.
# In terminals, Ctrl stays Ctrl (SIGINT, vim, fzf), and Ctrl+Shift+C/V
# copy and paste, like Ghostty on Linux.
#
# The config is copied (not symlinked) into ~/.config/karabiner on every
# rebuild. Karabiner can still write to it, but changes made in its GUI get
# overwritten next rebuild, so make changes here.
{ config, lib, pkgs, ... }:
let
  user = config.system.primaryUser;

  terminals = [
    "^com\\.mitchellh\\.ghostty"
    "^com\\.apple\\.Terminal$"
    "^com\\.googlecode\\.iterm2$"
  ];
  notInTerminal = [{ type = "frontmost_application_unless"; bundle_identifiers = terminals; }];
  inTerminal = [{ type = "frontmost_application_if"; bundle_identifiers = terminals; }];

  # Keys whose Ctrl combos get turned into Cmd combos. Tab and the arrow keys
  # are left out on purpose: Ctrl+Tab still switches browser tabs, and
  # Ctrl+arrows keep their macOS meaning (switch Space).
  ctrlToCmdKeys =
    lib.stringToCharacters "abcdefghijklmnopqrstuvwxyz0123456789"
    ++ [ "comma" "period" "slash" "hyphen" "equal_sign" "open_bracket" "close_bracket" ];

  remap = conditions: from: fromMods: toMods: {
    type = "basic";
    from = { key_code = from; modifiers = { mandatory = fromMods; optional = [ "shift" ]; }; };
    to = [{ key_code = from; modifiers = toMods; }];
    inherit conditions;
  };

  karabinerConfig = {
    global.show_in_menu_bar = true;
    profiles = [{
      name = "Default";
      selected = true;
      complex_modifications.rules = [
        {
          description = "Linux-style Ctrl outside terminals";
          manipulators =
            map (k: remap notInTerminal k [ "control" ] [ "left_command" ]) ctrlToCmdKeys
            ++ [
              # Ctrl+Backspace deletes a word
              (remap notInTerminal "delete_or_backspace" [ "control" ] [ "left_option" ])
            ];
        }
        {
          description = "Ctrl+Shift+C/V copy/paste in terminals";
          manipulators = map
            (k: {
              type = "basic";
              from = { key_code = k; modifiers.mandatory = [ "control" "shift" ]; };
              to = [{ key_code = k; modifiers = [ "left_command" ]; }];
              conditions = inTerminal;
            }) [ "c" "v" ];
        }
      ];
    }];
  };

  karabinerJson = pkgs.writeText "karabiner.json" (builtins.toJSON karabinerConfig);
in
{
  homebrew.casks = [ "karabiner-elements" ];

  system.activationScripts.postActivation.text = ''
    echo "installing karabiner config for ${user}..."
    install -d -o ${user} -g staff /Users/${user}/.config /Users/${user}/.config/karabiner
    install -m 644 -o ${user} -g staff ${karabinerJson} /Users/${user}/.config/karabiner/karabiner.json
  '';
}
