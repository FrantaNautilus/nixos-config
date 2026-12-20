{inputs, ...}: {
  nixos.modules.kodak = {
    # Enable SANE
    hardware.sane.enable = true;

    # Add the custom driver as an extra backend
    hardware.sane.extraBackends =
      if inputs ? kodak
      then [
        inputs.kodak.outputs.packages.x86_64-linux.default
      ]
      else [];

    # Modern kernels require udev rules for permissions
    services.udev.extraRules = ''
      ATTRS{idVendor}=="040a", ATTRS{idProduct}=="601d", MODE="0664", GROUP="scanner", ENV{libsane_matched}="yes"
    '';
  };
}
