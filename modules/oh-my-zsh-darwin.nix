# oh-my-zsh for macOS. On Linux, home.nix fetches it into ~/.oh-my-zsh; here
# we copy it in on rebuild instead. ~/.oh-my-zsh/custom is left to chezmoi
# (frisk2 theme), apart from the three plugins .zshrc looks for, which are
# wired up to their nixpkgs versions.
{ config, pkgs, ... }:
let
  user = config.system.primaryUser;
  omz = "/Users/${user}/.oh-my-zsh";
  plugins = "${omz}/custom/plugins";
in
{
  system.activationScripts.postActivation.text = ''
    echo "installing oh-my-zsh for ${user}..."
    ${pkgs.rsync}/bin/rsync -a --delete --chmod=u+w \
      --exclude=/custom/ --exclude=/cache/ --exclude=/log/ \
      ${pkgs.oh-my-zsh}/share/oh-my-zsh/ ${omz}/

    rm -rf ${plugins}/zsh-autosuggestions ${plugins}/zsh-syntax-highlighting ${plugins}/zsh-completions
    mkdir -p ${plugins}/zsh-autosuggestions ${plugins}/zsh-syntax-highlighting ${plugins}/zsh-completions
    echo "source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
      > ${plugins}/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
    echo "source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
      > ${plugins}/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh
    # completions are picked up from the plugin dir, which omz adds to fpath before compinit
    ln -s ${pkgs.zsh-completions}/share/zsh/site-functions/_* ${plugins}/zsh-completions/
    touch ${plugins}/zsh-completions/zsh-completions.plugin.zsh

    chown -R ${user}:staff ${omz}
  '';
}
