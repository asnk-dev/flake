{
  home =
    { pkgs, ... }:
    let
      commitMessagePanelPatch = pkgs.writeText "lazygit-commit-message-panel.patch" (
        builtins.replaceStrings [ "\n|" ] [ "\n " ] ''
          Open commit panel from custom command output
          Ported from https://github.com/jesseduffield/lazygit/commit/e6e4f7232c8e31039d45aab191cb617e870590b8 to v0.66.3.

          diff --git a/docs-master/Custom_Command_Keybindings.md b/docs-master/Custom_Command_Keybindings.md
          index 55e14d5..048983e 100644
          --- a/docs-master/Custom_Command_Keybindings.md
          +++ b/docs-master/Custom_Command_Keybindings.md
          @@ -56,7 +56,7 @@ For a given custom command, here are the allowed fields:
          || prompts | A list of prompts that will request user input before running the final command | no |
          || loadingText | Text to display while waiting for command to finish | no |
          || description | Label for the custom command when displayed in the keybindings menu | no |
          -| output | Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), and 'popup' shows it in a popup. | no |
          +| output | Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), 'popup' shows it in a popup, and 'commitMessagePanel' opens the commit message panel with the command output as the initial message. | no |
          || outputTitle | The title to display in the popup panel if output is set to 'popup'. If left unset, the command will be used as the title. | no |
          || after | Actions to take after the command has completed | no |
          |
          diff --git a/pkg/config/user_config.go b/pkg/config/user_config.go
          index 140defc..f7ca694 100644
          --- a/pkg/config/user_config.go
          +++ b/pkg/config/user_config.go
          @@ -757,8 +757,8 @@ type CustomCommand struct {
          |	LoadingText string `yaml:"loadingText" jsonschema:"example=Loading..."`
          |	// Label for the custom command when displayed in the keybindings menu
          |	Description string `yaml:"description"`
          -	// Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), and 'popup' shows it in a popup.
          -	Output string `yaml:"output" jsonschema:"enum=none,enum=terminal,enum=log,enum=logWithPty,enum=popup"`
          +	// Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), 'popup' shows it in a popup, and 'commitMessagePanel' opens the commit message panel with the command output as the initial message.
          +	Output string `yaml:"output" jsonschema:"enum=none,enum=terminal,enum=log,enum=logWithPty,enum=popup,enum=commitMessagePanel"`
          |	// The title to display in the popup panel if output is set to 'popup'. If left unset, the command will be used as the title.
          |	OutputTitle string `yaml:"outputTitle"`
          |	// Actions to take after the command has completed
          diff --git a/pkg/config/user_config_validation.go b/pkg/config/user_config_validation.go
          index ef6f6c3..ab41595 100644
          --- a/pkg/config/user_config_validation.go
          +++ b/pkg/config/user_config_validation.go
          @@ -295,7 +295,7 @@ func validateCustomCommands(customCommands []CustomCommand) error {
          |			}
          |
          |			if err := validateEnum("customCommand.output", customCommand.Output,
          -				[]string{"", "none", "terminal", "log", "logWithPty", "popup"}); err != nil {
          +				[]string{"", "none", "terminal", "log", "logWithPty", "popup", "commitMessagePanel"}); err != nil {
          |				return err
          |			}
          |		}
          diff --git a/pkg/gui/services/custom_commands/client.go b/pkg/gui/services/custom_commands/client.go
          index 3f16b8b..afff7bc 100644
          --- a/pkg/gui/services/custom_commands/client.go
          +++ b/pkg/gui/services/custom_commands/client.go
          @@ -26,6 +26,7 @@ func NewClient(
          |		sessionStateLoader,
          |		helpers.Suggestions,
          |		helpers.MergeAndRebase,
          +		helpers.WorkingTree,
          |	)
          |	keybindingCreator := NewKeybindingCreator(c)
          |
          diff --git a/pkg/gui/services/custom_commands/handler_creator.go b/pkg/gui/services/custom_commands/handler_creator.go
          index 6046d97..9c929b6 100644
          --- a/pkg/gui/services/custom_commands/handler_creator.go
          +++ b/pkg/gui/services/custom_commands/handler_creator.go
          @@ -23,6 +23,7 @@ type HandlerCreator struct {
          |	menuGenerator        *MenuGenerator
          |	suggestionsHelper    *helpers.SuggestionsHelper
          |	mergeAndRebaseHelper *helpers.MergeAndRebaseHelper
          +	workingTreeHelper    *helpers.WorkingTreeHelper
          |}
          |
          |func NewHandlerCreator(
          @@ -30,6 +31,7 @@ func NewHandlerCreator(
          |	sessionStateLoader *SessionStateLoader,
          |	suggestionsHelper *helpers.SuggestionsHelper,
          |	mergeAndRebaseHelper *helpers.MergeAndRebaseHelper,
          +	workingTreeHelper *helpers.WorkingTreeHelper,
          |) *HandlerCreator {
          |	resolver := NewResolver(c.Common)
          |	menuGenerator := NewMenuGenerator(c.Common)
          @@ -41,6 +43,7 @@ func NewHandlerCreator(
          |		menuGenerator:        menuGenerator,
          |		suggestionsHelper:    suggestionsHelper,
          |		mergeAndRebaseHelper: mergeAndRebaseHelper,
          +		workingTreeHelper:    workingTreeHelper,
          |	}
          |}
          |
          @@ -328,6 +331,13 @@ func (self *HandlerCreator) finalHandler(customCommand config.CustomCommand, ses
          |			return err
          |		}
          |
          +		if customCommand.Output == "commitMessagePanel" {
          +			self.c.OnUIThread(func() error {
          +				return self.workingTreeHelper.HandleCommitPressWithMessage(strings.TrimRight(output, "\r\n"), false)
          +			})
          +			return nil
          +		}
          +
          |		if customCommand.Output == "popup" {
          |			if strings.TrimSpace(output) == "" {
          |				output = self.c.Tr.EmptyOutput
          diff --git b/pkg/integration/tests/custom_commands/commit_message_panel_output.go b/pkg/integration/tests/custom_commands/commit_message_panel_output.go
          new file mode 100644
          index 0000000..d89814f
          --- /dev/null
          +++ b/pkg/integration/tests/custom_commands/commit_message_panel_output.go
          @@ -0,0 +1,51 @@
          +package custom_commands
          +
          +import (
          +	"github.com/jesseduffield/lazygit/pkg/config"
          +	. "github.com/jesseduffield/lazygit/pkg/integration/components"
          +)
          +
          +var CommitMessagePanelOutput = NewIntegrationTest(NewIntegrationTestArgs{
          +	Description:  "Using custom command output to prefill the commit message panel",
          +	ExtraCmdArgs: []string{},
          +	Skip:         false,
          +	SetupRepo: func(shell *Shell) {
          +		shell.CreateFileAndAdd("myfile", "myfile content")
          +	},
          +	SetupConfig: func(cfg *config.AppConfig) {
          +		cfg.GetUserConfig().CustomCommands = []config.CustomCommand{
          +			{
          +				Key:         config.Keybinding{"a"},
          +				Context:     "files",
          +				Command:     `printf "generated subject\n\ngenerated body\n"`,
          +				LoadingText: "Generating commit message",
          +				Output:      "commitMessagePanel",
          +			},
          +		}
          +	},
          +	Run: func(t *TestDriver, keys config.KeybindingConfig) {
          +		t.Views().Files().
          +			IsFocused().
          +			Press(config.Keybinding{"a"})
          +
          +		t.ExpectPopup().CommitMessagePanel().
          +			Title(Equals("Commit summary")).
          +			Content(Equals("generated subject")).
          +			SwitchToDescription().
          +			Title(Equals("Commit description")).
          +			Content(Equals("generated body")).
          +			SwitchToSummary().
          +			Confirm()
          +
          +		t.Views().Files().
          +			IsEmpty()
          +
          +		t.Views().Commits().
          +			Focus().
          +			Lines(
          +				Contains("generated subject").IsSelected(),
          +			)
          +
          +		t.Views().Main().Content(MatchesRegexp("generated subject\n\\s*\n\\s*generated body"))
          +	},
          +})
          diff --git a/pkg/integration/tests/test_list.go b/pkg/integration/tests/test_list.go
          index 97a225f..eb336ba 100644
          --- a/pkg/integration/tests/test_list.go
          +++ b/pkg/integration/tests/test_list.go
          @@ -190,6 +190,7 @@ var tests = []*components.IntegrationTest{
          |	custom_commands.AccessCommitProperties,
          |	custom_commands.BasicCommand,
          |	custom_commands.CheckForConflicts,
          +	custom_commands.CommitMessagePanelOutput,
          |	custom_commands.ConditionalPromptFalseString,
          |	custom_commands.ConditionalPromptFalseValue,
          |	custom_commands.ConditionalPrompts,
          diff --git a/schema-master/config.json b/schema-master/config.json
          index 869b8fb..b8b3075 100644
          --- a/schema-master/config.json
          +++ b/schema-master/config.json
          @@ -138,9 +138,10 @@
          |            "terminal",
          |            "log",
          |            "logWithPty",
          -            "popup"
          +            "popup",
          +            "commitMessagePanel"
          |          ],
          -          "description": "Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), and 'popup' shows it in a popup."
          +          "description": "Where the output of the command should go. 'none' discards it, 'terminal' suspends lazygit and runs the command in the terminal (useful for commands that require user input), 'log' streams it to the command log, 'logWithPty' is like 'log' but runs the command in a pseudo terminal (can be useful for commands that produce colored output when the output is a terminal), 'popup' shows it in a popup, and 'commitMessagePanel' opens the commit message panel with the command output as the initial message."
          |        },
          |        "outputTitle": {
          |          "type": "string",
        ''
      );
      lazygitWithCommitMessagePanel = pkgs.lazygit.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [ commitMessagePanelPatch ];
      });
    in
    {
      programs.lazygit = {
        enable = true;
        package = lazygitWithCommitMessagePanel;
        enableFishIntegration = true;
        settings = {
          git.commit.signOff = true;
          services."forge.asnk.io" = "gitea:forge.asnk.io";
          customCommands = [
            {
              key = "C";
              context = "files";
              description = "Create a Conventional Commit";
              loadingText = "Creating commit";
              prompts = [
                {
                  type = "menu";
                  title = "Commit type";
                  key = "Type";
                  options = [
                    {
                      name = "build";
                      description = "Build system or dependencies";
                      value = "build";
                      key = "b";
                    }
                    {
                      name = "chore";
                      description = "Maintenance work";
                      value = "chore";
                      key = "c";
                    }
                    {
                      name = "ci";
                      description = "CI configuration";
                      value = "ci";
                      key = "i";
                    }
                    {
                      name = "docs";
                      description = "Documentation";
                      value = "docs";
                      key = "d";
                    }
                    {
                      name = "feat";
                      description = "New feature";
                      value = "feat";
                      key = "f";
                    }
                    {
                      name = "fix";
                      description = "Bug fix";
                      value = "fix";
                      key = "x";
                    }
                    {
                      name = "perf";
                      description = "Performance improvement";
                      value = "perf";
                      key = "p";
                    }
                    {
                      name = "refactor";
                      description = "Code restructuring";
                      value = "refactor";
                      key = "r";
                    }
                    {
                      name = "revert";
                      description = "Revert a previous change";
                      value = "revert";
                      key = "v";
                    }
                    {
                      name = "style";
                      description = "Formatting only";
                      value = "style";
                      key = "s";
                    }
                    {
                      name = "test";
                      description = "Tests";
                      value = "test";
                      key = "t";
                    }
                  ];
                }
                {
                  type = "input";
                  title = "Scope";
                  key = "Scope";
                }
                {
                  type = "menu";
                  title = "Breaking change?";
                  key = "Breaking";
                  options = [
                    {
                      name = "No";
                      value = "";
                      key = "n";
                    }
                    {
                      name = "Yes";
                      value = "!";
                      key = "y";
                    }
                  ];
                }
              ];
              output = "commitMessagePanel";
              command = "printf '%s(%s)%s: ' {{.Form.Type | quote}} {{.Form.Scope | quote}} {{.Form.Breaking | quote}}";
            }
          ];
        };
      };

      stylix.targets.lazygit.enable = true;
    };
}
