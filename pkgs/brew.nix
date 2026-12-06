{ ... }: {
  enable = true;
  onActivation.cleanup = "zap";
  onActivation.upgrade = true;
  onActivation.autoUpdate = true;
  brews = [
    "pueue"
  ];
  casks = [
    "claude-code@latest"
    "copilot-money"
    "cursor"
    "orbstack"
    "ghostty"
    "helium-browser"
    "karabiner-elements"
    "linear"
    "lunar"
    "monodraw"
    "neat"
    "raycast"
    "rex-app"
    "signal"
    "steam"
    "tickernotch"
    "zoom"
  ];
}
