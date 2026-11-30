# Karabiner-Elements: PC-style modifiers on a Mac keyboard.
#
# - Cmd and Ctrl are swapped everywhere (simple modification), so the key in
#   the Ctrl position does Cmd things: Ctrl+C/V/T/W/F/etc. work like on Linux.
# - Word vs line text navigation is swapped to match: physical Ctrl+Left/Right
#   (Cmd after the swap) moves by word, Option+Left/Right jumps to line
#   start/end. Shift is allowed for selection. Backspace follows the same split.
#
# Complex rules see keys after simple modifications, so they match on
# "command" for the physical Ctrl key.
#
# The config is copied (not symlinked) into ~/.config/karabiner on every
# rebuild. Karabiner can still write to it, but changes made in its GUI get
# overwritten next rebuild, so make changes here.
{ config, lib, pkgs, ... }:
let
  user = config.system.primaryUser;

  swap = a: b: [
    { from.key_code = a; to = [{ key_code = b; }]; }
    { from.key_code = b; to = [{ key_code = a; }]; }
  ];

  remap = key: fromMod: toMod: withShift: {
    type = "basic";
    from = {
      key_code = key;
      modifiers = { mandatory = [ fromMod ]; } // lib.optionalAttrs withShift { optional = [ "shift" ]; };
    };
    to = [{ key_code = key; modifiers = [ toMod ]; }];
  };

  swapWordLine = key: withShift: [
    (remap key "command" "option" withShift)
    (remap key "option" "command" withShift)
  ];

  karabinerConfig = {
    global.show_in_menu_bar = true;
    profiles = [{
      name = "Default";
      selected = true;
      virtual_hid_keyboard.keyboard_type_v2 = "ansi";
      simple_modifications =
        swap "left_command" "left_control"
        ++ swap "right_command" "right_control";
      complex_modifications.rules = [{
        description = "Swap word/line nav: physical Ctrl (Cmd after swap) = word, Option = line";
        manipulators =
          swapWordLine "left_arrow" true
          ++ swapWordLine "right_arrow" true
          ++ swapWordLine "delete_or_backspace" false;
      }];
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
