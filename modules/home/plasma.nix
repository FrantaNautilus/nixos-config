{...}: {
  homeManager.modules.plasma = {osConfig, ...}: {
    qt.platformTheme.name = "kde6";

    programs.plasma = {
      enable = true;
      input.keyboard.layouts =
        [{layout = "us";}]
        ++ osConfig.private.user0.layoutsExtra;
      configFile = {
        baloofilerc."Basic Settings"."Indexing-Enabled" = false;
        kwinrc = {
          Desktops = {
            Number = {
              value = 4;
              immutable = true;
            };
            Rows = {
              value = 2;
              immutable = true;
            };
          };
          TabBox.LayoutName = "compact";
        };
      };
    };
  };
}
