# Model configuration for chief-coding-assistant
# Declares all model options with sensible defaults that can be overridden at build time.
{ lib, config, ... }:

let
  inherit (lib) mkOption types;
in
{
  options.chief.models = {
    big = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Primary/architect model for complex reasoning and orchestration";
    };

    small = mkOption {
      type = types.str;
      default = "github-copilot/claude-sonnet-4.5";
      description = "Lightweight model for simple tasks";
    };

    explore = mkOption {
      type = types.str;
      default = "github-copilot/claude-sonnet-4.5";
      description = "Exploration and scout model for quick codebase analysis";
    };

    exploreBig = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Deep analysis model for thorough codebase exploration";
    };

    general = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "General-purpose agent model";
    };

    implementerBig = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Large implementer model for complex languages (Nix, CUDA, TLA+)";
    };

    implementerSmall = mkOption {
      type = types.str;
      default = "github-copilot/claude-sonnet-4.5";
      description = "Fast implementer model for standard languages (Rust, Haskell, Python)";
    };

    review1 = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "First code reviewer model";
    };

    review2 = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Second code reviewer model";
    };

    review3 = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Third code reviewer model";
    };

    web = mkOption {
      type = types.str;
      default = "amazon-bedrock/global.anthropic.claude-opus-4-6-v1";
      description = "Web search agent model";
    };
  };
}
