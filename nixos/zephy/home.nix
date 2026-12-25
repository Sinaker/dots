
{ config, pkgs, inputs, lib, ... }:

let
  repos = import ./repos.nix;
in
{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
    inputs.caelestia-shell.homeManagerModules.default
  ];
  

  home.username = "zephy";
  home.homeDirectory = "/home/zephy";
  home.stateVersion = "26.05";

  #########################
  # DOTS
  xdg.configFile."hypr".source = "${config.home.homeDirectory}/dots/config/hypr";
  #########################
  programs.bash = {
    enable = true;

    initExtra = ''
      export PATH="$HOME/.local/bin:$PATH"
    '';
  };

  ###############################
  # FISH
  programs.fish = {
    enable = true;

    # Disable welcome message
    interactiveShellInit = ''
      set fish_greeting
    '';

    # Aliases
    shellAliases = {
      ll = "eza -la";
      ls = "eza";
      cat = "bat";
      rebuild = "sudo nixos-rebuild switch";
      update = "sudo nixos-rebuild switch --upgrade";
      c = "clear";
    };
  };
  ####################################

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };
  
  # Git
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Kanishk Pandey";
        email = "135948593+Sinaker@users.noreply.github.com";
      };

      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  # Clone configured repositories into ~/REPOS
  home.activation.cloneRepos =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      REPOS_DIR="$HOME/REPOS"

      run mkdir -p "$REPOS_DIR"

      ${lib.concatMapStringsSep "\n" (repo: ''
        TARGET="$REPOS_DIR/${repo.name}"

        if [ ! -d "$TARGET/.git" ]; then
          run ${pkgs.git}/bin/git clone \
            ${lib.escapeShellArg repo.url} \
            "$TARGET"
        else
          echo "Repository ${repo.name} already exists. Skipping."
        fi
      '') repos}
    '';

  # Native Nix packages
  home.packages = with pkgs; [
    gh
    fastfetch
    tree
    qdirstat
    vscodium
    discord
    pinta
    gnome-calculator
    omp
    orca
    localsend

    botw
  ];


  # Flatpak applications
  services.flatpak = {
    enable = true;

    packages = [
      "io.github.TeamWheelWizard.WheelWizard"
      "com.super_productivity.SuperProductivity"
      "info.cemu.Cemu"
      "com.rustdesk.RustDesk"
    ];
  };

  # Caelestia
  programs.caelestia = {
    enable = true;
    systemd = {
      enable = false; # if you prefer starting from your compositor
      target = "graphical-session.target";
      environment = [];
    };
    settings = {
      bar.statusIcons = [
        { id = "lockStatus"; enabled = true; }
        { id = "network"; enabled = true; }
        { id = "bluetooth"; enabled = true; }
        { id = "battery"; enabled = true; }
      ];
      services = {
        audioIncrement = 5;
        maxVolume = 1.3;
      };
      session.commands.logout = [
        "hyprctl"
        "dispatch"
        "hl.dsp.exit()"
      ];
    };
    cli = {
      enable = true; # Also add caelestia-cli to path
      settings = {
        theme.enableGtk = false;
      };
    };
  };

  programs.home-manager.enable = true;
}
