{...}: {
  homeManager.modules.tui = {pkgs, ...}: {
    home.packages = with pkgs; [
      nnn
      just
      zip
      xz
      unzip
      p7zip
      ripgrep
      jq
      yq-go
      eza
      fzf
      btop
      powertop
      lazydocker
      mtr
      iperf3
      dnsutils
      ldns
      aria2
      socat
      nmap
      ipcalc
      binutils
      glow
    ];
  };
}
