# Example: Chief Coding Assistant

A production-grade opencode configuration with multiple AI providers, a roster
of specialized agents, and deny-by-default permissions. This is a real working
setup — use it as a reference for building your own multi-agent workflow or
import it directly and override what you need.

Features:
- **Deny-by-default permissions** with fine-grained tool access
- **Multiple AI providers**: Modal AI, Ollama (local), Amazon Bedrock
- **Primary agents**: `chief` (orchestrator), `bird` (drinking-bird loop), `plan` (planning), `invoicer` (invoice processing)
- **Subagent roster**: Language experts (Rust, Haskell, Python, Nix, CUDA, ReScript), code reviewers, codebase explorers
- **Tilth MCP** for fast code navigation (automatically provided via Nix flake)

## Model Configuration

Models are now configured at build time via the `chief.models.*` options, with sensible defaults that can be overridden. This eliminates the need for runtime environment variables.

### Default Models (from `models.nix`)

| Option | Default | Used For |
|--------|---------|----------|
| `chief.models.big` | `amazon-bedrock/global.anthropic.claude-opus-4-6-v1` | Primary/architect model for complex reasoning |
| `chief.models.small` | `github-copilot/claude-sonnet-4.5` | Lightweight tasks |
| `chief.models.explore` | `github-copilot/claude-sonnet-4.5` | Fast exploration scouts |
| `chief.models.exploreBig` | `amazon-bedrock/global.anthropic.claude-opus-4-6-v1` | Deep codebase analysis |
| `chief.models.general` | `github-copilot/claude-sonnet-4.5` | General-purpose agent |
| `chief.models.implementerBig` | `amazon-bedrock/global.anthropic.claude-opus-4-6-v1` | Large implementers (Nix, CUDA, TLA+) |
| `chief.models.implementerSmall` | `github-copilot/claude-sonnet-4.5` | Fast implementers (Rust, Haskell, Python) |
| `chief.models.review1` | `github-copilot/claude-sonnet-4.5` | simple code reviewer |
| `chief.models.review2/3` | `amazon-bedrock/global.anthropic.claude-opus-4-6-v1` | 2 parallel code reviewers |
| `chief.models.web` | `amazon-bedrock/global.anthropic.claude-opus-4-6-v1` | Web search agent |

### Override at Build Time

Override any model by adding a module with your custom configuration:

```nix
# Override specific models
pkgs.lib.opencode.wrapOpenCode {
  name = "my-opencode";
  opencode = opencode.packages.x86_64-linux.default;
  modules = [
    ocnix.nixosModules.example-chief-coding-assistant
    {
      # Override specific models, others use defaults
      chief.models = {
        big = "openai/gpt-4";
        small = "openai/gpt-3.5-turbo";
        review1 = "anthropic/claude-opus-4";
        # All other models keep their defaults from models.nix
      };
    }
  ];
}
```

See `flake.nix` packages section for a complete example (`my-opencode-custom`).

## Tilth MCP Installation

This configuration uses the [Tilth](https://github.com/jahala/tilth) MCP server for fast, tree-sitter-powered code navigation. Tilth is automatically provided through the Nix flake's overlay.

### For NixOS Services

When deploying as a NixOS service, tilth is automatically available via the overlay. See `service.nix` for a complete example:

```nix
{
  services.opencode.instances.chief-assistant = {
    directory = "/srv/projects/my-project";
    
    # tilth is provided by pkgs.tilth from the overlay
    path = [ pkgs.tilth pkgs.git pkgs.ripgrep ];
    
    configFile = pkgs.lib.opencode.mkOpenCodeConfig [
      ocnix.nixosModules.example-chief-coding-assistant
    ];
  };
}
```

### For Standalone Use

For standalone use (outside NixOS services), install tilth via:

```bash
# Via cargo
cargo install tilth

# Via npm/npx
npx tilth

# Via Nix profile
nix profile install github:jahala/tilth

# Or ensure the ocnix overlay is applied and tilth will be in your pkgs
```

## Usage

### Build the config file

```bash
nix build .#examples.chief-coding-assistant
cat result  # opencode.json
```

### Add to your flake

```nix
{
  inputs.ocnix.url = "github:jmatsushita/ocnix";

  outputs = { self, nixpkgs, ocnix, ... }:
  let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
      overlays = [ ocnix.overlays.default ];
    };
  in {
    packages.x86_64-linux.my-opencode = pkgs.lib.opencode.wrapOpenCode {
      name = "opencode";
      modules = [
        ocnix.examples.chief-coding-assistant
        # Your local overrides:
        { opencode.model = "anthropic/claude-opus-4-5"; }
      ];
    };
  };
}
```

### Extend or override modules

```nix
# Override the primary model for a specific project
pkgs.lib.opencode.mkOpenCodeConfig [
  (import "${ocnix}/examples/chief-coding-assistant")
  { opencode.model = "openai/o3"; }
]
```

## Module Structure

```
chief-coding-assistant/
├── default.nix         — top-level settings (model, share, plugins, lsp, compaction)
├── models.nix          — model configuration options with defaults (overridable at build time)
├── providers.nix       — Modal AI, Ollama, Amazon Bedrock
├── mcp.nix             — Tilth code navigation MCP server
├── permissions.nix     — deny-by-default permission policy
└── agents/
    ├── primary.nix     — chief, bird, plan, explore, general, invoicer
    ├── implementers.nix — language expert subagents
    ├── reviewers.nix   — code review panel (3 parallel instances)
    └── explorers.nix   — codebase exploration & research agents
```

## Complete Schema Coverage

This example demonstrates full schema parity with the upstream opencode configuration schema.
All previously unsupported field families are now fully modeled:

- **Provider registry metadata** (`npm`, `name`, `models`): Custom OpenAI-compatible providers can specify their npm package, display name, and per-model capability metadata (capabilities, token limits, modalities). See `providers.nix`.
- **Path-scoped permissions** (`external_directory`): The `permission` map now supports nested path-glob rules under `external_directory`, allowing fine-grained filesystem access control. See `permissions.nix`.
- **Per-skill permissions** (`skill`): Skill-level permission maps are supported — each skill name maps independently to `allow`, `ask`, or `deny`. See `permissions.nix`.
- **Agent compatibility flag** (`primary`): The `primary` boolean field is now typed on agents. When `primary = true` and `mode` is unset, the config emitter normalizes to `mode = "primary"`. When `mode` is explicitly set, it takes precedence.
