{ pkgs, pkgs2, spkgs, pkgsld, strawberry, mpv-ffmpeg, ... }: {

  # boot.kernelPackages = pkgs.linuxPackages_latest; # Ласт ядро линуха (было 7.2.3)
  boot.kernelPackages = pkgs.linuxPackages; # Ласт LTS ядро линуха

  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = true; # <-- положили в /EFI/BOOT/BOOTX64.EFI
      useOSProber = true;
      memtest86.enable = true;
    };
    efi.canTouchEfiVariables = false; # <-- обязательно false при removable
  };

  # Всплывающее меню для ввода пароля
  security.polkit.enable = true;
  systemd = {
    user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          Restart = "on-failure";
          RestartSec = 1;
          TimeoutStopSec = 10;
        };
    };
  };

  services = {
    gvfs.enable = true; # Mount, trash, and other functionalities for file manager
    flatpak.enable = true;
    # languagetool = {
    #   enable = true;
    #   port = 8090;
    # };
  };

  programs = {
    nix-ld = {
      enable = true;
      libraries = with pkgsld; [
        stdenv.cc.cc
        # For Throne 1.2.1
        # kdePackages.qtbase
        # kdePackages.qttools
        # kdePackages.qtwayland
        # kdePackages.qtsvg
        # kdePackages.qtimageformats
        # util-linux
        # zlib
        # zstd
        # mesa
        # libGL
        # libglvnd
        # libxkbcommon
        # freetype
        # fontconfig
        # libx11
        # libxext
        # libxrandr
        # libxrender
        # libxcursor
        # libxxf86vm
        # libxi
        # libxcb
        # libxfixes
        # libxcb-util
        # libxcb-keysyms
        # libxcb-wm
        # libxcb-image
        # libxcb-render-util
        # xcb-util-cursor
        # glib
        # dbus
        # krb5
      ];
    };

    ssh.startAgent = true;
    gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-qt;
    };

    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override { # Зависимости для нужных мне приложений
        extraPkgs = pkgs: with pkgs; [ libpng libpng12 libepoxy pcre2 double-conversion ];
      };
    };

    # gamemode.enable = true;
    # steam = {
    #   enable = true;
    #   remotePlay.openFirewall = true;
    #   dedicatedServer.openFirewall = true;
    #   localNetworkGameTransfers.openFirewall = true;
    # };
  };

  hardware = {
    opentabletdriver.enable = true;
    keyboard.qmk.enable = true;
  };

  #####################################################
  ## Ниже есть пакеты, связанные с этими настройками ##
  #####################################################

  hm.programs = {
    foot = {
      enable = true;
      server.enable = true; # включает systemd user-сервис foot --server

      settings = {
        main = {
          pad = "5x5";
          # term = "xterm-256color";
        };
        scrollback = {
          lines = 10000; # в foot по умолчанию 1000 строк
        };
      };
    };
    alacritty = {
      enable = true;
      settings.window.padding = { x = 5; y = 5; };
    };
    kitty = { # Кривой ssh, но быстрый протокол рендера видео
      enable = true;
      shellIntegration.enableZshIntegration = true;
      settings.window_padding_width = 5;
    };
    zellij = { # Если раньше запускал zellij, то удали сток config.kdl
      enable = true;
      settings.keybinds = {
        # shared_except = { # Выключает бинды в locked mode
        #   _args = [ "locked" ];
        shared = { # Бинды работают всегда, даже в locked mode
          "bind \"Ctrl Tab\"" = { GoToNextTab = {}; };
          "bind \"Ctrl Shift Tab\"" = { GoToPreviousTab = {}; };
        };
      };
    };
  };
  services.tumbler.enable = true; # XFCE Thumbnails
  programs = {
    xfconf.enable = true; # Thunar configs
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-media-tags-plugin
        thunar-archive-plugin
        thunar-volman
      ];
    };
  };

  environment.systemPackages = with pkgs; [

    #####################################################
    ## Выше есть настройки, связанные с этими пакетами ##
    #####################################################

    foot
    alacritty ueberzugpp
    kitty
    catfish xfce4-exo # thunar
    zellij

    #############
    ## Wayland ##
    #############

    wl-clipboard
    cliphist
    wtype
    ydotool
    pass-wayland
    wlr-randr
    wlprop
    wev
    libinput
    grim
    slurp
    satty
    wayfreeze
    qt5.qtwayland
    qt6.qtwayland
    # sdl12-compat # sdl1 не работает с wayland, это фикс мб

    ##########
    ## Code ##
    ##########

    # vscode-fhs
    spkgs.neovim
    tree-sitter
    ripgrep
    fd

    clang-tools
    clang
    gcc
    nixd
    gnumake
    yaml-language-server
    taplo
    # rust-analyzer

    python3
    # uv
    # basedpyright
    # python3Packages.pip

    pkgs2.go_latest
    pkgs2.gopls
    pkgs2.delve
    pkgs2.golangci-lint

    pkgs2.protobuf
    pkgs2.protoc-gen-go
    pkgs2.protoc-gen-go-grpc

    lua5_1
    luajit
    luajitPackages.luarocks
    lua-language-server

    bash-language-server
    # shellcheck
    # shfmt

    sqlite
    dbeaver-bin

    nodejs_24
    emmet-language-server
    vscode-langservers-extracted
    typescript-language-server
    tailwindcss-language-server
    svelte-language-server
    tailwindcss_4

    pkgs2.godot
    # pkgs2.gdtoolkit_4
    # pkgs2.ldtk

    # pkgs2.k3d
    # pkgs2.k3s
    # pkgs2.k9s
    # pkgs2.kubectl
    # pkgs2.kubernetes-helm


    ##############
    ## Terminal ##
    ##############

    zip unzip gnutar p7zip bzip2
    unar unrar-wrapper
    openssl wget curl git delta tree
    xdg-utils usbutils exiftool
    f2fs-tools exfat lm_sensors
    pwgen jq imagemagick
    gnugrep rsync fastfetch bat
    fzf killall libxml2 brightnessctl
    miller gawk tokei pciutils
    gitui fclones timer aria2
    inetutils playerctl libnotify
    pkgs2.yt-dlp
    pkgs2.gallery-dl
    mpv-ffmpeg.ffmpeg
    # mpv-ffmpeg.svt-av1

    android-tools
    scrcpy # Стримить мобилу/камеру на пк по usb


    ###########
    ## Files ##
    ###########

    ffmpegthumbnailer
    gnome-epub-thumbnailer
    # nufraw-thumbnailer # Thumbnailer for .raw images from digital cameras
    # mcomix # Thumbnailer for .crb comicbook archives (требует mupdf, который крашит систему)
    # f3d # Thumbnailer for 3D files, including glTF, stl, step, ply, obj, fbx. (требует openturns, который крашит систему)
    openscad # 3D model previews (stl, off, dxf, scad, csg). Этот именно для ranger

    kdePackages.kimageformats # Image format plugins for Qt
    spkgs.libsForQt5.kimageformats
    kdePackages.qtimageformats # Image formats: TIFF, MNG, TGA, WBMP
    spkgs.libsForQt5.qt5.qtimageformats
    kdePackages.qtsvg
    kdePackages.karchive # Plugin for Krita and OpenRaster images
    webp-pixbuf-loader
    gdk-pixbuf.dev
    libwebp libavif libheif
    libjxl jxrlib libraw librsvg
    libgsf # .odf support
    poppler
    freetype
    imath
    openexr


    ###########
    ## Games ##
    ###########

    # lutris # Не всё через `wine game.exe` работает на nixos нормально
    # heroic

    pkgs2.protonup-qt
    # steam-run # Запуск бинарей в окружении, похожем на steam runtime
    wine-wayland
    winetricks
    # protontricks

    dxvk # Direct3D 8/9/10/11
    vkd3d # Direct3D 12
    vkd3d-proton


    ###########
    ## Icons ##
    ###########

    adwaita-icon-theme
    spkgs.libsForQt5.breeze-icons # qt5
    kdePackages.breeze-icons # qt6
    papirus-icon-theme
    material-icons
    gruvbox-plus-icons


    ############
    ## Random ##
    ############

    pkgs2.telegram-desktop

    librewolf
    firefox
    chromium
    # floorp-bin


    evince # Смотреть документы (так же превью PDF файлов для Thunar) (не читает FB2)
    # papers # Современная замена для evince под GTK4. Оба от gnome
    libreoffice
    # hunspell # Проверка орфографии для libreoffice
    # hunspellDicts.ru_RU # Словарь
    # hunspellDicts.en_US # Словарь
    calibre # Работа с ebook. Иногда даёт thumbnail в файловом менеджере
    # drawio # Diagrams. Вроде даёт thumbnail в ranger
    spkgs.xournalpp


    # eloquent # GUI для LanguageTool
    obsidian
    anki
    spkgs.planify


    strawberry.strawberry
    obs-studio
    picard # Массовый редактор метаданных музыки
    # mousai
    spek # Спектрограмма аудио
    qview # Умеет в анимированный webp и avif, но не умеет в apng
    krita
    blender
    upscayl # Open Source AI Image Upscaler
    # davinci-resolve


    file-roller
    qbittorrent
    thunderbird


    qmk vial
    # gucharmap # Проверка шрифтов. Какой шрифт какие символы отображает
    vulkan-tools
    libsecret
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-serif
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    noto-fonts-monochrome-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.noto
    nerd-fonts.caskaydia-mono
    carlito
    terminus_font
    inconsolata
    font-awesome
    liberation_ttf
    dejavu_fonts
    cantarell-fonts
    unifont
    unifont_upper
  ];
}
