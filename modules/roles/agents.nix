{ inputs, ... }:
{
  imports = with inputs.self.aspects; [
    tern
    tokens-cli
    llm-agents
  ];

  home =
    { pkgs, ... }:
    {
      home = {
        packages = with pkgs; [
          glib
          bubblewrap
          llm-agents.omp
          llm-agents.orca
          llm-agents.codex
          llm-agents.chatgpt
          llm-agents.antigravity-cli
        ];
      };
    };
}
