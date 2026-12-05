# Тут будут пакеты, которые требуют внешнего бинарного кеша, иначе будет компиляция.
# Бинарный кеш добавляется в packages.nix.
# Если ставить систему с нуля, то NixOS сначала пытается билдить пакеты
# и лишь после этого читает бинарный кеш.
# То есть он начнёт компилировать эти пакеты вместо скачивания.
# Чтоб это исправить, надо сначала закомментировать импорт этого файла,
# сделать ребилд, чтоб активировать бинарны кеш из packages.nix,
# и только после этого делать ребилд с импортом этого файла, чтоб скачать пакеты.

# Если добавлять бинарный кеш в файле flake.nix вместо других, то проблемы выше не будет.
# Сначала активируется кеш и только потом будет скачивание софта.
# Но тогда бинарный кеш не будет работать с nix-shell. Он активен лишь на этот flake проект.
# Если хочешь везде бинарный кеш, то добавляй и в packages.nix, и во flake.nix.

{ pkgs, inputs, ... }: {

  imports = [
    inputs.mchose.nixosModules.default
    inputs.n9ctrl.nixosModules.default
    inputs.waybar-climate.nixosModules.default
  ];

  hardware.mchose.enable = true;
  hardware.n9ctrl.enable = true;
  hardware.waybar-climate.enable = true;

  environment.systemPackages = [
    # inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-stable
    # inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.freesmlauncher
    inputs.swayimg.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
