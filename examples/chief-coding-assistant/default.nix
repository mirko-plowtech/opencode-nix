# Chief Coding Assistant — root module
# Imports all sub-modules and declares top-level options.
#
# Model configuration is now handled via the chief.models.* options
# which can be overridden at build time instead of using env vars.
{ config, ... }:

{
  imports = [
    ./models.nix
    ./providers.nix
    ./mcp.nix
    ./permissions.nix
    ./agents/primary.nix
    ./agents/implementers.nix
    ./agents/reviewers.nix
    ./agents/explorers.nix
  ];

  opencode = {
    snapshot = false;
    model = config.chief.models.big;
    small_model = config.chief.models.small;
    share = "disabled";
    plugin = [ "@tarquinen/opencode-dcp@v3.1.12" ];
    lsp = false;
    compaction = {
      auto = true;
    };
  };
}
