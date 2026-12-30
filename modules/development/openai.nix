{inputs, ...}: {
  nixos.modules.openai = {pkgs, ...}: let
    agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    environment.systemPackages = [agents.codex agents.chatgpt pkgs.bubblewrap];
  };
}
