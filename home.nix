{ config, lib, pkgs, ... }:

{
  home.username = "dash";
  home.homeDirectory = "/home/dash";
  home.stateVersion = "24.11";

  # default apps to gnome dark default theming
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    # 26.05 changed the gtk4 theme default to null; keep applying our theme to GTK4 apps
    gtk4.theme = config.gtk.theme;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
      name = "rose-pine";
      package = pkgs.rose-pine-hyprcursor;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "adwaita-dark";
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita-dark";
    };
  };

  home.packages = with pkgs; [
    # development
    git
    gh # github
    direnv
    chezmoi
    vscode
    slack

    # lsps
    nixd
    (lib.lowPrio rust-analyzer)
    angular-language-server
    bash-language-server
    clang-tools # clangd - c, c++
    omnisharp-roslyn # OmniSharp, c#
    elixir-ls
    gopls
    golangci-lint-langserver
    haskellPackages.haskell-language-server
    terraform-ls
    helm-ls
    hyprls
    vscode-langservers-extracted # html, css, json, eslint
    typescript-language-server
    jq-lsp
    lua-language-server
    marksman
    markdown-oxide
    pyright
    svelte-language-server
    vue-language-server
    yaml-language-server
    zls

    # formatters
    nixpkgs-fmt
    prettier
    eslint
    csharpier
    shfmt
    yamlfmt
    taplo
    sqlfluff
    shellcheck

    # runtime/languages
    deno
    fnm
    nodejs_22
    uv
    python3
    rustup
    gcc
    go
    gopls
    gotools


    # rust tooling
    cargo-expand
    cargo-watch
    cargo-edit
    cargo-audit
    cargo-info
    rusty-man

    # networking
    wget
    bind # dig, nslookup
    whois
    traceroute
    nmap # service discovery
    ipcalc
    iperf3
    mtr
    tcpdump
    netcat
    socat
    sshfs
    websocat
    dnsutils
    httpie # client
    siege # load test/benchmarking

    # network monitoring
    bandwhich
    iftop
    nload

    # proxy/tunnel
    proxychains
    ngrok

    # cli utils
    uutils-coreutils-noprefix # swap gnu coreutils for uutils aliases
    fzf
    ripgrep
    ripgrep-all
    bat
    eza # better ls
    fd
    jq
    yq
    gitui
    dua
    htop
    btop
    fastfetch
    tokei # count code tokens
    tree-sitter

    # cloud
    docker-compose
    terraform
    azure-cli
    awscli2
    doctl

    # style
    matugen
    pywal
    rose-pine-hyprcursor

    # laptop
    brightnessctl

    # media
    obs-studio
    imagemagick

    # harnesses
    opencode
    codex

    thunderbird
    libreoffice
    betterdiscordctl
    teams-for-linux
  ];

  home.activation.betterdiscord = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.betterdiscordctl}/bin/betterdiscordctl install || true
  '';

  home.file.".oh-my-zsh/custom/themes/frisk2.zsh-theme".enable = false;

  # Install oh-my-zsh from GitHub
  home.file.".oh-my-zsh" = {
    source = pkgs.fetchFromGitHub {
      owner = "ohmyzsh";
      repo = "ohmyzsh";
      rev = "master";
      sha256 = "cu+QEDG/Wt3PYt1w5DQMH0DU2/JdwXKU974gG65XAaY=";
    };
    recursive = true;
  };

  # program configurations
  programs = {
    zsh = {
      enable = false;
    };

    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      # 26.05 flipped these defaults to false; keep the providers we had
      withRuby = true;
      withPython3 = true;
      # 26.05's neovim module always generates init.lua (for the provider
      # host paths), which clobbers the LazyVim starter's init.lua. Re-add
      # the bootstrap so it loads lua/config/lazy.lua from ~/.config/nvim.
      initLua = ''
        require("config.lazy")
      '';
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [ "--cmd cd" ];
    };

    nix-index = {
      enable = true;
      enableZshIntegration = true;
    };

    waybar = {
      enable = true;
      systemd.enable = true;
    };

    home-manager.enable = true;
  };

  # default to nvim as editor
  xdg.mime.enable = true;
  xdg.mimeApps.enable = true;
  xdg.mimeApps.defaultApplications = {
    "text/plain" = [ "nvim.desktop" ];
  };

  xdg.desktopEntries.nvim = {
    name = "Neovim";
    genericName = "Text Editor";
    exec = "ghostty -e nvim %F";
    terminal = false;
    mimeType = [ "text/plain" "text/markdown" ];
    categories = [ "Development" "TextEditor" ];
  };

  # feh wrapper, so it's selectable in Rofi, and can open arbitrary folders
  home.file.".local/bin/feh-browser" = {
    text = ''
      #!/usr/bin/env bash
      dir=$(${pkgs.findutils}/bin/find ${config.home.homeDirectory} -type d | ${pkgs.rofi}/bin/rofi -dmenu -p "Select directory:")
      [ -n "$dir" ] && ${pkgs.feh}/bin/feh "$dir"
    '';
    executable = true;
  };

  xdg.desktopEntries.feh-browser = {
    name = "Feh";
    genericName = "Image Viewer";
    comment = "Browse images from selected directory";
    exec = "${config.home.homeDirectory}/.local/bin/feh-browser";
    icon = "image-x-generic";
    terminal = false;
    type = "Application";
    categories = [ "Graphics" "Photography" "Viewer" ];
  };
}
