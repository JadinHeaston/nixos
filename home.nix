{ config, pkgs, inputs, vars, ... }:

{
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
  ];

  home.username = vars.username;
  home.homeDirectory = "/home/${vars.username}";
  home.stateVersion = "26.05";

  # Default editor
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    SUDO_EDITOR = "${pkgs.neovim}/bin/nvim";
  };

  programs.plasma = {
    enable = true;

    # Declaratively manage Plasma configuration.
    overrideConfig = true;

    # Appearance
    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      colorScheme = "BreezeDark";
      theme = "breeze-dark";
    };

    # Panel
    panels = [
      {
	# Main taskbar.
        location = "bottom";
	screen = "all";
        height = 44;
        floating = false;
	hiding = "dodgewindows";

        widgets = [
          "org.kde.plasma.kickoff"

          {
            iconTasks = {
              launchers = [
                "applications:org.kde.dolphin.desktop"
                "applications:org.kde.konsole.desktop"
                "applications:firefox.desktop"
              ];
            };
          }

          "org.kde.plasma.systemtray"

          {
            digitalClock = {
              date = {
                enable = true;
                position = "belowTime";
                format = "isoDate";
              };

              time = {
                showSeconds = "always";
              };
            };
          }
        ];
      }
    ];

    # KDE configuration files
    configFile = {
      "kdeglobals" = {
        General = {
          AccentColor = "255,137,53";
        };
      };

      "kwinrc" = {
        Plugins = {
          shakecursorEnabled = false;
        };

        ElectricBorders = {
          Top = "None";
          TopRight = "None";
          Right = "None";
          BottomRight = "None";
          Bottom = "None";
          BottomLeft = "None";
          Left = "None";
          TopLeft = "None";
        };

        "Effect-overview" = {
          BorderActivate = 9;
        };

        EdgeBarrier = {
          EdgeBarrier = 0;
          CornerBarrier = false;
        };

        Windows = {
          ElectricBorderMaximize = true;
          ElectricBorderTiling = true;
        };
      };

      "ksmserverrc" = {
        General = {
          loginMode = "emptySession";
        };
      };

    };
  };
}

