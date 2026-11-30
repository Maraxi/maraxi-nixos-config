{ config, ... }: {
  # Enable OpenGL
  hardware.graphics.enable = true;

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    # Enable this if you have graphical corruption issues or application crashes after waking
    # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
    # of just the bare essentials.
    powerManagement.enable = true;

    # Use the nvidia-suspend/nvidia-resume systemd services (nvidia-sleep.sh) instead of the kernel suspend notifier.
    # They switch to another VT around the sleep, so Hyprland releases the GPU while it resumes.
    # With the notifier, a monitor hotplug event during resume hung the GSP firmware and left both displays black.
    powerManagement.kernelSuspendNotifier = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    # Support is limited to the Turing and later architectures. Full list of
    # supported GPUs is at:
    # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
    open = true;

    # Save the VRAM on suspend to RAM instead of a file in /tmp on the encrypted SSD.
    # Do not use this for hibernation, the contents would be lost when the machine powers off.
    moduleParams.nvidia.NVreg_TemporaryFilePath = "/dev/shm";

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Both monitors are on the nvidia card, the Raphael iGPU has no display attached.
  # Keep it out of the suspend/resume path while debugging the wake-up hang with black displays.
  boot.blacklistedKernelModules = [ "amdgpu" ];

  # Allow all SysRq commands (e.g. Alt+Druck+W to dump blocked tasks after a hung resume).
  boot.kernel.sysctl."kernel.sysrq" = 1;
}
