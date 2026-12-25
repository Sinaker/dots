# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:


{
  imports =
    [ # Include the results of the hardware scan.
      /etc/nixos/hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.resumeDevice = (builtins.head config.swapDevices).device;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  nix.settings.experimental-features = ["nix-command" "flakes"];
  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  
  # Enable networking
  networking.networkmanager.enable = true;

  # Parallel builds
  nix.settings = {
    max-jobs = 2;
    cores = 8;
  };

  services.logind = {
    settings = {
      Login = {
        HandlePowerKey = "suspend";
        HandlePowerKeyLongPress = "poweroff";
      };
    };
  };

  ##########################################################
  # Mincraft
  nix.settings = {
    substituters = [
      "https://prismlauncher-nodrm.cachix.org"
    ];

    trusted-public-keys = [
      "prismlauncher-nodrm.cachix.org-1:WBEIX+tR4W4fE3tHDlGIGp3gyHbljnG97LfJpjCr3oQ="
    ];
  };
  ##########################################################
  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;
  services.flatpak.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  # SDDM
  services.displayManager.sddm = {
    enable = true;
    theme = "pixie";
    wayland.enable = true; # Optional: for Wayland sessions

    # Crucial for Qt6: Use the KDE/Qt6 build of SDDM to fix missing
    # cursors and module errors.
    package = pkgs.kdePackages.sddm;

    # Required dependencies for Qt6 themes
    extraPackages = [
      pkgs.kdePackages.qtsvg
      pkgs.kdePackages.qtdeclarative
      pkgs.kdePackages.qt5compat
    ];
  };
  # services.desktopManager.plasma6.enable = true;
  programs.kdeconnect.enable = true;
  programs.fish.enable = true;
  
  ######## STUPID PYTHON #############
  documentation.doc.enable = false;


  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable Bluetooth
  hardware.bluetooth.enable = true;
  # services.blueman.enable = true;
  services.dbus.packages = [ pkgs.bluez ];

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  services.upower = {
    enable = true;
  };
  services.power-profiles-daemon.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."zephy" = {
    isNormalUser = true;
    description = "Kanishk";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "kvm" "docker"];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Install firefox.
#  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  services.tailscale.enable = true;
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    git
    hyprpolkitagent
    ffmpeg
    chromium
    vlc
    nomacs

    jq
    unzip
    kdePackages.dolphin
    thunar
    upower

    ###LANGS###
    bun


    btop
    telegram-desktop
    zapzap # Whatsapp
    p7zip
    ghostty
    qbittorrent
    cloudflared
    
    # Clipboard
    cliphist
    wl-clipboard

    easyeffects
    pwvucontrol
    alsa-utils
    inxi
    steam-run

    # Power tools
    powertop
    lm_sensors

    #Flake installs
    zen-browser
    ytm-rs
    pixie
    
    # Langs
    python3
    uv

    # FOR CAELESTIA
    hyprmod 
    # Notifications
    libnotify

    # Screenshots
    swappy
    grim
    slurp

    # Styling
    dart-sass

    # Clipboard
    wl-clipboard
    cliphist

    # Screen recording
    gpu-screen-recorder
    ffmpeg

    # Desktop utilities
    glib
    fuzzel

    # Python build dependencies
    python3Packages.build
    python3Packages.installer
    python3Packages.hatchling
    python3Packages.hatch-vcs

    # Wine (for Windows SSF2 versions)
    wineWow64Packages.stableFull
    winetricks

    # Minecraft
    prismlauncher-nodrm
  ];
  programs.steam = {
    enable = true;

    package = pkgs.steamWithMillennium.override {
      extraEnv = let
        sls = inputs.sls-steam.packages.${pkgs.stdenv.hostPlatform.system}.sls-steam;
      in {
        LD_AUDIT = "${sls}/library-inject.so:${sls}/SLSsteam.so";
      };
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      vpl-gpu-rt
    ];
  };

##############################################################
  # MAKE SSF2 WORK
programs.nix-ld = {
  enable = true;
  libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      openssl
      curl
      glib
      fontconfig
      freetype
      libGL
      libx11
      libxext
      libxrender
      libxcb
      libxkbcommon
      libXi
      libXcursor
      libXrandr
      libXinerama
      libSM
      libICE
      nss
      wayland
    ];
  };
###############################################################

  # Battery and power management
  # services.tlp = {
  #   enable = true;

  #   settings = {
  #     # CPU behaviour when plugged in
  #     CPU_SCALING_GOVERNOR_ON_AC = "performance";

  #     # CPU behaviour on battery
  #     CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

  #     # Energy efficiency preference
  #     CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
  #     CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

  #     # WiFi power saving
  #     WIFI_PWR_ON_BAT = "on";

  #     # USB power saving
  #     USB_AUTOSUSPEND = 1;
  #   };
  # };

  # Intel thermal management
  services.thermald.enable = true;

  # Diable nixos power plans
  # services.power-profiles-daemon.enable = false;

  # CoolerControl
  programs.coolercontrol.enable = true;
################################################################
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake ~/dots/nixos#nixos --impure";
    update = "sudo nix flake update --flake ~/dots/nixos";
    upgrade = "sudo nixos-rebuild switch --flake ~/dots/nixos#nixos --upgrade --impure";
  };
################################################################
  virtualisation.docker = {
    enable = true;
  };
  systemd.services.docker.wantedBy = lib.mkForce [];
  systemd.sockets.docker.wantedBy = lib.mkForce [];

  # QEMU/KVM + libvirt6 o
  virtualisation.libvirtd = {
    enable = true;

    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
    };
    qemu.vhostUserPackages = with pkgs; [
      virtiofsd
      ];
  };

  # GUI manager
  programs.virt-manager.enable = true;

  # USB device redirection
  virtualisation.spiceUSBRedirection.enable = true;


###############################################################
  # HYPRLAND
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
};
###############################################################
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
