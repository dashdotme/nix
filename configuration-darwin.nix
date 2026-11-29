{ lib, pkgs, self, ... }:
{
  imports = [ ./modules/oh-my-zsh-darwin.nix ];

  nix = {
    package = pkgs.nixVersions.latest;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
    optimise.automatic = true;
    gc = {
      automatic = true;
      interval = { Weekday = 0; Hour = 2; Minute = 0; };
      options = "--delete-older-than 30d";
    };
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [ "electron-39.8.10" ];
  };

  time.timeZone = "Australia/Brisbane";

  fonts.packages = with pkgs; [
    lexend
    font-awesome
    nerd-fonts.jetbrains-mono
  ];

  # below currently serves in place of a home manager config for darwin
  environment.systemPackages = with pkgs; [
    # basics
    neovim
    jq
    yq
    tmux
    lftp
    fd
    ripgrep
    tree
    eza
    fzf
    zoxide
    htop
    btop
    fastfetch
    colordiff
    dos2unix
    curl
    gnugrep
    rsync
    wget
    parallel
    syncthing
    fnm
    chezmoi
    rclone
    git
    gh
    gitui
    bat
    dua
    tokei
    procs
    ripgrep-all
    tree-sitter
    imagemagick
    uutils-coreutils-noprefix # gnu-style coreutils, like linux

    # ai
    claude-code
    codex
    opencode

    # languages
    uv
    deno
    go
    gotools
    nodejs_22
    rustup
    cargo-expand
    cargo-watch
    cargo-edit
    cargo-audit
    cargo-info
    rusty-man

    # clouds
    awscli2
    doctl

    # nix
    direnv

    # network
    bandwhich
    iftop
    nload
    ipcalc
    nmap
    mtr
    iperf3
    socat
    websocat
    httpie
    siege
    whois
    dnsutils
    ngrok
    proxychains-ng

    # lsps
    shellcheck
    shfmt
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
    python312Packages.python-lsp-server
    pyright
    ruff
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
    stylua

  ];

  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "uninstall"; # set to uninstall or zap later
    };

    brews = [

      "azcopy"
      "azure-cli"
      "azure-functions-core-tools@4"

      "microsoft/mssql-release/mssql-tools"
      "microsoft/mssql-release/mssql-tools18"

      "hashicorp/tap/terraform"
      "hashicorp/tap/packer"

      "powershell"

      "duti" # CLI - fix file associations
      "smartmontools" # hardware monitoring

      "postgresql@14"
      "postgresql@15"
      "postgresql@16"
      { name = "postgresql@17"; start_service = true; link = true; } # matches linux hosts

      "pyenv-virtualenv"

      "python@3.13"

      "libmemcached"

      "clamav"

      "podman"

    ];

    casks = [
      "dotnet-sdk"
      "ghostty@tip"
      "orbstack"
      "visual-studio-code"

      "bitwarden"
      "google-chrome"
      "firefox"
      "obsidian"
      "spotify"
      "keymapp" # zsa voyager
    ];

    taps = [
      "hashicorp/tap"
      "microsoft/mssql-release"
    ];

  };

  system.configurationRevision = self.rev or self.dirtyRev or null;

  system.stateVersion = 6;
}
