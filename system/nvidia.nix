{ config, lib, ... }: {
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
    package =
      let
        nvidiaPackages = config.boot.kernelPackages.nvidiaPackages;
      in
      # 620.73.04 and 620.85.02 hang on about every third resume from S3: "Lost display notification", then both monitors
      # stay black (spin in the GSP RPC or in dpPreModeset, see NVIDIA/open-gpu-kernel-modules#1392, #1380 and #1405).
      # 595.112.07 (the nixpkgs default until 2026-11-28) did not show it.
      # Version-gated: once nixpkgs moves past 620.85.02, the new default is used again.
      if lib.versionAtLeast "620.85.02" nvidiaPackages.stable.version then
        nvidiaPackages.mkDriver {
          version = "595.112.07";
          sha256_64bit = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
          sha256_aarch64 = "sha256-7qQuOKX9xS/wpKa+bEOqsS2euJjJu182vl+6UU6bxR0=";
          openSha256 = "sha256-nQnXGCcvo4i7eGaVft3Xc9dRUPPH0v9Zi87cfI4i/Ys=";
          settingsSha256 = "sha256-2bWSou/9J3EojhSRXBol/+yGGu2XZ6EuCptb5qXHM14=";
          persistencedSha256 = "sha256-cGMEUXN7WPu822zZDLTSu6Owj8VXG4PNmhe9oKqMMKI=";
        }
      else
        nvidiaPackages.stable;
  };

  # Both monitors are on the nvidia card, the Raphael iGPU has no display attached.
  # Keep it out of the suspend/resume path while debugging the wake-up hang with black displays.
  boot.blacklistedKernelModules = [ "amdgpu" ];

  # Allow all SysRq commands (e.g. Alt+Druck+W to dump blocked tasks after a hung resume).
  boot.kernel.sysctl."kernel.sysrq" = 1;
}
