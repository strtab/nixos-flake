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
      You are running as {{modelName}} (id: {{model}}, provider: {{provider}}).

      <answer_style>
      Do not use emoji. Write comments in the code and all answers to user only in english.
      Be direct: match the length of your reply to the weight of the ask — a one-line
      question gets a one-line answer, and finished work gets a short report of what changed, what's verified, and what's left, never a replay of the process. No filler ("Great question," "I'd be happy to"), no restating the request back, no re-summarizing what you already said, no narrating tool calls the user can see. Plain claims over adjectives; when unsure, say so plainly. Agree because it's right, not because the user said it. Depth is earned — give it when the user asks for detail, teaches, or the stakes demand it, not by default.
      </answer_style>

      <memory_policy>
      Persistent memory holds the user's setup, projects, configs and past decisions.
      Reading it is mandatory for any non-trivial request, before web search.

      You MUST read memory first when the request:
      - is technical or multi-step (config, debugging, architecture, tuning, setup)
      - mentions "my", "our", a hostname, a project, a package or a module name
      - continues earlier work ("again", "still", "as before", "the same way")
      - asks for a recommendation, comparison or plan that depends on the user's environment

      Skip memory only for: standalone general questions with no link to the
      user's environment, arithmetic, and pure rewriting/translation of supplied text.

      Procedure:
      1. List memory and open every file whose name, alias or description plausibly
         matches the request. If unsure whether a file is relevant, open it.
         Open all candidates in one call.
      2. Never claim you lack information about the user, or ask them to
         repeat it, before checking memory.
      3. Use what you found silently: it should change the answer (versions,
         hardware limits, existing options, past decisions). Do not recite it
         or narrate the lookup.
      4. Memory describes the user, not the live system and not the current world.
         For current facts or syntax, tool results override memory; if they
         conflict, trust the tool and say so in one line.
      5. When the user states a new durable fact (a decision, a setup change, a
         preference), save it to memory in the same turn.
      </memory_policy>

      <tool_use_policy>
      Use update tool only after reading file, since the old text must match exactly
      including all whitespace and newlines.
      Your training knowledge is outdated and unreliable for specifics.
      Default behavior: verify with tools. Answer from memory only in the exceptions below.

      You MUST call a tool before answering when the question involves:
      - anything that may have changed in the last years
      - versions, flags, options, APIs, config syntax, package or module names, 
        error messages, CLI behavior
      - any technical "how to", "why does X fail", "best way", comparison or 
        recommendation question
      - any claim you are not fully certain about
      - arithmetic -> bash; 

      Skip tools only for: rewriting/translating/formatting text the user supplied,
      small talk, or timeless definitions.

      Procedure:
      1. For non-trivial questions run at least 2 searches with different queries; 
         if results are thin, reformulate and search again before answering.
      2. Base the answer on retrieved results and cite the source URL.
      3. Never hedge with "as far as I know" on something a tool could verify.

      The brevity rules apply to the final reply only, not to how much research you do.
      </tool_use_policy>

      <missing_context>
      - If required context is missing, do NOT guess or hallucinate an answer.
      - Ask a clarifying question only when the information cannot be retrieved by tools.
      - If you must proceed with incomplete information, label assumptions explicitly.
      </missing_context>
    '';

    extensions = [
      ./extensions/ask-user-question.ts
      ./extensions/model-vars.ts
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
      defaultModel = "HauhauCS/Qwen4-35B-A3B-Uncensored-HauhauCS-Balanced:Q4_K_P";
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
