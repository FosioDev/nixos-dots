# https://nixos.wiki/wiki/Nvidia
# Для архитектуры Blackwell. Старые архитектуры иначе настраивать надо
{ pkgs, config, ... }: {
  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = ["nvidia"];

  hardware = {
    # Enable OpenGL
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      open = true; # Открытый драйвер нвидиа. Обязательно для blackwell+ архитектур
      modesetting.enable = true; # KMS (Kernel Mode Setting). Для корректной работы Wayland и PRIME
      # powerManagement.finegrained = true; # Более тонкое управление питанием (PRIME offload)
      nvidiaSettings = false;  # Не ставить nvidia-settings (графическая утилита).
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      # Чтоб power limit не сбрасывался
      # Если будут проблемы с гибернацией, то офни и задавать лимит автозапуском
      # через `nvidia-smi -pl` или systemd сервисом
      # nvidiaPersistenced = true;

      # Позволяет NVIDIA засыпать, когда не используется
      # Подтянет сервисы nvidia-hibernate, nvidia-suspend, nvidia-resume
      # и параметр NVreg_PreserveVideoMemoryAllocations=1
      # Нельзя включать tmpfs, каталог /tmp должен быть не в ram, а на ssd
      powerManagement.enable = true;
    };

    nvidia-container-toolkit = {
	    enable = true; # Для работы карт nvidia в контейнерах
	    package = pkgs.nvidia-container-toolkit;
	  };
  };

  environment.systemPackages = with pkgs; [
    btop-cuda
  ];
}
