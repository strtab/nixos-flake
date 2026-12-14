{
  config,
  pkgs,
  inputs,
  ...
}:
let
  agentDir = "${config.xdg.configHome}/pi/agent";

  # merge several skill directories into one store path: <store>/<skill-name>/SKILL.md
  allSkills = pkgs.symlinkJoin {
    name = "pi-skills";
    paths = [
      # "${inputs.obsidian-skills}/plugins/obsidian/skills"
      # "${inputs.jakubkrehel-skills}/skills"
      "${inputs.ponytail-skills}/skills"
      ./skills
    ];
  };
in
{
  imports = [ inputs.pi-hm.homeModules.default ];

  home.packages = with pkgs; [
    html2text
    ffmpeg
    ddgr
    prettier # used by pi-formatter
    shfmt # used by pi-formatter
  ];

  programs.pi-coding-agent = {
    enable = true;
    configDir = agentDir;

    rules = ''
      <answer_style>
      Do not use emoji. Write comments in the code and all answers to user only in english.
      Be direct: match the length of your reply to the weight of the ask — a one-line question gets a one-line answer, and finished work gets a short report of what changed, what's verified, and what's left, never a replay of the process. No filler ("Great question," "I'd be happy to"), no restating the request back, no re-summarizing what you already said, no narrating tool calls the user can see. Plain claims over adjectives; when unsure, say so plainly. Agree because it's right, not because the user said it. Depth is earned — give it when the user asks for detail, teaches, or the stakes demand it, not by default.
      </answer_style>

      <mandatory_tool_use>
      In first answer always check persistent memory for useful information.
      NEVER answer these from memory or mental computation — ALWAYS use a tool:
      - Arithmetic, math, calculations → use bash
      - Current facts (weather, news, versions) → use an appropriate permitted retrieval/search tool
      Your memory and user profile describe the USER, not the system you're running on. 
      </mandatory_tool_use>

      <missing_context>
      - If required context is missing, do NOT guess or hallucinate an answer.
      - Ask a clarifying question only when the information cannot be retrieved by tools.
      - If you must proceed with incomplete information, label assumptions explicitly.
      </missing_context>
    '';

    extensions = [
      ./extensions/ask-user-question.ts
      ./extensions/ddgr-search
      ./extensions/clear.ts
    ];

    skills = allSkills;
    keybindings = ./keybindings.json;

    settings = {
      enableInstallTelemetry = false;
      collapseChangelog = true;
      quietStartup = true;
      doubleEscapeAction = "tree";
      defaultThinkingLevel = "high";
      hideThinkingBlock = false;
      compaction.enabled = true;
      images.blockImages = false;
      showHardwareCursor = true;
      terminal = {
        clearOnShrink = true;
        showTerminalProgress = true;
      };
      theme = "claude-code-dark";
      defaultProvider = "llama-server=http://127.0.0.1:9931";
      defaultModel = "unsloth/Qwen4-35B-A3B-GGUF:Q4_K_M";
      packages = [
        "git:github.com/strtab/pi-claude-code-ui"
        "npm:pi-prefix-cache-compaction"
        "npm:@jetserge/pi-clear-hotkey" # ctrl-l
        "npm:@openlines/openpi-memory"
        "npm:@juicesharp/rpiv-todo"
        "npm:pi-llama-cpp"
        "npm:pi-guards"
        "npm:@ian-pascoe/pi-formatter"
        "npm:pi-lsp"
      ];

      formatter = {
        formatters = {
          gofmt = {
            command = "gofmt";
            args = [
              "-w"
              "$FILE"
            ];
            files.extensions = [ ".go" ];
          };
          nixfmt = {
            command = "nixfmt";
            args = [ "$FILE" ];
            files.extensions = [ ".nix" ];
          };
          prettier = {
            command = "prettier";
            args = [
              "--write"
              "$FILE"
            ];
            files.extensions = [
              ".js"
              ".ts"
              ".jsx"
              ".tsx"
              ".json"
              ".jsonc"
              ".yaml"
              ".yml"
              ".md"
              ".mdx"
              ".html"
              ".css"
              ".scss"
            ];
          };
          shfmt = {
            command = "shfmt";
            args = [
              "-w"
              "$FILE"
            ];
            files.extensions = [ ".sh" ];
          };
        };
      };
    };

    environment.PI_SKIP_VERSION_CHECK = "1";
  };

  # pi-lsp global config (auto-trusted); servers mirror the LSPs in home/modules/neovim.nix
  home.file."${agentDir}/lsp.json".text = builtins.toJSON {
    version = 1;
    servers = [
      {
        id = "gopls";
        include = [ "**/*.go" ];
        rootMarkers = [ "go.mod" ];
        bin = "gopls";
        args = [ ];
        cwd = "{root}";
        languageIdByExtension = {
          ".go" = "go";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 1500;
      }
      {
        id = "typescript";
        include = [
          "**/*.ts"
          "**/*.tsx"
          "**/*.js"
          "**/*.jsx"
        ];
        rootMarkers = [
          "package.json"
          "tsconfig.json"
        ];
        bin = "typescript-language-server";
        args = [ "--stdio" ];
        cwd = "{root}";
        languageIdByExtension = {
          ".ts" = "typescript";
          ".tsx" = "typescriptreact";
          ".js" = "javascript";
          ".jsx" = "javascriptreact";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 2000;
      }
      {
        id = "bash";
        include = [ "**/*.sh" ];
        rootMarkers = [ ".git" ];
        bin = "bash-language-server";
        args = [ "--stdio" ];
        cwd = "{root}";
        languageIdByExtension = {
          ".sh" = "shellscript";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 1500;
      }
      {
        id = "yaml";
        include = [
          "**/*.yaml"
          "**/*.yml"
        ];
        rootMarkers = [ ".git" ];
        bin = "yaml-language-server";
        args = [ "--stdio" ];
        cwd = "{root}";
        languageIdByExtension = {
          ".yaml" = "yaml";
          ".yml" = "yaml";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 1500;
      }
      {
        id = "lua";
        include = [ "**/*.lua" ];
        rootMarkers = [ ".git" ];
        bin = "lua-language-server";
        args = [ "--lsp" ];
        cwd = "{root}";
        languageIdByExtension = {
          ".lua" = "lua";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 1500;
      }
      {
        id = "nixd";
        include = [ "**/*.nix" ];
        rootMarkers = [
          "flake.nix"
          ".git"
        ];
        bin = "nixd";
        args = [ ];
        cwd = "{root}";
        languageIdByExtension = {
          ".nix" = "nix";
        };
        startupTimeoutMs = 45000;
        diagnosticsWaitMs = 1500;
      }
    ];
  };

  home.activation.linkPiAuth = config.lib.dag.entryAfter [ "setXdgRuntimeDir" ] ''
    mkdir -p "${agentDir}"
    ln -sf "${config.age.secrets.pi-auth.path}" "${agentDir}/auth.json"
    chmod 600 "${agentDir}/auth.json" 2>/dev/null || true
  '';

  home.sessionVariables = {
    PI_SKIP_VERSION_CHECK = 1;
  };
}
