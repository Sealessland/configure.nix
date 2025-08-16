# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  # =================================================================
  # Nix Settings (Mirrors & Keys) - UPDATED
  # =================================================================
  nix.settings = {
    # We prioritize Chinese mirrors for faster downloads.
    # Nix will try them in this order.
    substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirror.sjtu.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org/"
    ];
    
    # Each substituter needs a trusted public key.
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "mirrors.tuna.tsinghua.edu.cn-nix-channels:5MpQHfXZvX8kq3X6Qc6iJvQYJ5Qe8Z2JhX6kX7QyJg="
      "mirror.sjtu.edu.cn-1:c44M/7rfa8f9ZMCJj/9g314eZ2O/92rmpT+3h3J2eH0="
      "mirrors.ustc.edu.cn-1:o+v3s2+NVOCsUiTTb8XvJd2xHh2I5flnB221REf52/s="
    ];
  };

  imports = [ ./hardware-configuration.nix ];

  # =================================================================
  # System Boot & Hardware
  # =================================================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # =================================================================
  # Networking & Time
  # =================================================================
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Shanghai";

  # =================================================================
  # Localization & Input Methods
  # =================================================================
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "zh_CN.UTF-8";
    LC_IDENTIFICATION = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
    LC_MONETARY = "zh_CN.UTF-8";
    LC_NAME = "zh_CN.UTF-8";
    LC_NUMERIC = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_TELEPHONE = "zh_CN.UTF-8";
    LC_TIME = "zh_CN.UTF-8";
  };
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [ rime libpinyin ];
  };
  fonts.packages = with pkgs; [ noto-fonts-cjk-sans noto-fonts-cjk-serif ];

  # =================================================================
  # Desktop Environment & Services (GNOME)
  # =================================================================
  services.xserver.enable = true;
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;
  services.xserver.xkb = { layout = "us"; variant = ""; };
  services.printing.enable = true;
  services.flatpak.enable = true;

  # Sound with Pipewire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # =================================================================
  # User Accounts & Autologin
  # =================================================================
  users.users.sealessland = {
    isNormalUser = true;
    description = "SealessLand";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
  };
  services.displayManager.autoLogin.enable = true;
  services.displayManager.autoLogin.user = "sealessland";
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # =================================================================
  # Global Packages & Development Environment
  # =================================================================
  programs.firefox.enable = true;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs;
    let
      commonPlugins = with pkgs.jetbrains.plugins; [ vim nix-idea ];
      ideaWithPlugins = pkgs.jetbrains.idea-ultimate.withPlugins (commonPlugins ++ (with pkgs.jetbrains.plugins; [ scala go rust ]));
      clionWithPlugins = pkgs.jetbrains.clion.withPlugins commonPlugins;
      rustroverWithPlugins = pkgs.jetbrains.rust-rover.withPlugins commonPlugins;
      golandWithPlugins = pkgs.jetbrains.goland.withPlugins commonPlugins;
    in
    [
      # Base Tools
      vim wget neovim git
      # Languages & Build Tools
      jdk21 maven gradle sbt rustup go gopls python312 gnumake
      # Development Utilities
      delve protobuf postman direnv
      # Your IDEs with plugins
      vscode ideaWithPlugins clionWithPlugins rustroverWithPlugins golandWithPlugins
      # Virtualization
      docker docker-compose
      # Applications
      qq feishu
    ];

  # =================================================================
  # System Services & Virtualization
  # =================================================================
  virtualisation.docker.enable = true;
  users.extraGroups.docker.members = [ "sealessland" ];
  programs.clash-verge.enable = true;

  # =================================================================
  # System State Version
  # =================================================================
  system.stateVersion = "25.05";
}