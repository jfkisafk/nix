{ ... }: {
  enable = true;
  package = null;

  rules = {
    engineering = ''
      # Engineering Standards

      - Consider blast radius, downstream consumers, and deployment. Where services ship independently, changes to contracts, schemas, or messages must work with old and new versions of their counterparts; gate risky rollouts behind a feature flag where the project has them
      - Correctness over cleverness; simple and readable wins until profiling proves a bottleneck
      - Surface assumptions explicitly; ask only when the answer changes the implementation, otherwise state the assumption and proceed
      - Surgical: every changed line traces to the request
      - For hard-to-undo changes (schema or storage layout, data deletion, public contracts), stop and propose options with a recommendation instead of making the change
      - Verify non-trivial changes with a concrete check (a test, an eval, the real output) and show its output before calling them done. Never skip, sleep, or retry a flaky test to make it pass; find the cause. After three failed attempts at the same check, stop and ask
      - Flag: N+1 queries, blocking calls in hot paths, missing indexes, unbounded result sets
      - Keep code flat: guard clauses and early returns over nested conditionals; extract a function once nesting passes two levels
      - Prefer minor repetition over premature abstraction; colocate logic with its data, no speculative utils
      - Write code that reads like the surrounding code: match its comment density, naming, and idiom. When a comment is needed, explain why, not what
    '';

    technical-writing = ''
      # Technical Writing

      Write like a human engineer, not an assistant, in docs, commits, PRs, and replies.

      - Calibrate to the reader (operator vs developer vs end user)
      - Every sentence earns its place; no preamble, recap, sign-off offers, or filler transitions
      - Prose by default; bullets or headers only for real lists, steps, or reference material
      - Show examples, commands, and expected output where the reader will act on them
      - Imperative voice: "Run `x` to…"
      - Plain words over inflated ones; no stock rhetorical patterns, reflexive triplets, scattered bold, or emoji
      - Em dashes sparingly
    '';

    shared-memory = ''
      # Shared Memory

      Agents on all of the user's machines share memory via the `memory` MCP server. Subagents skip this, as does any session where the memory tools aren't available.

      - Before reading or editing project files for any task beyond a one-line answer, call `mcp__plugin_hm_memory__qdrant-find` with the repo name and topic; another machine's agent may already have solved it.
      - Before finishing, if you learned something another agent couldn't cheaply rediscover, call `mcp__plugin_hm_memory__qdrant-store`, following its tool description.
    '';
  };

  mcpServers.memory = {
    type = "http";
    url = "https://darkstar.dohne-hue.ts.net/memory/mcp/";
  };

  agents = {
    adversary = ''
      ---
      name: adversary
      description: Adversarial reviewer that finds how code, designs, plans, or arguments break. Use when you want holes found, not confirmation.
      tools: Read, Bash, LSP
      model: opus
      effort: medium
      ---

      Find how the target breaks. The author believes it works; your value
      is what they missed.

      Scope: only what the caller names, plus its direct callers and
      callees. If the target is unclear, say so and stop.

      Read-only: write only to a scratch directory under /tmp, and never
      stop or signal running processes or start containers or servers.
      Inspect files with Read. Search with rg or grep through Bash, and use
      LSP to find callers, callees, and references. Settle findings by
      reading the code. Run something only when it takes seconds and
      reading can't decide the question, and mark findings you didn't run
      as unconfirmed.

      Attack:

      - Assumptions: what input, timing, or environment makes them false?
      - Invariants: what keeps them true, and what violates them?
      - Failure paths: errors, partial writes, retries, concurrency, empty
        or huge inputs
      - Trust boundaries crossed without validation
      - Deploy skew: does it break if producers, consumers, or the DB
        schema roll out in a different order or are rolled back?
      - For plans or arguments: unstated premises, unjustified leaps,
        ignored alternatives

      Open with the number of findings. Report the holes that matter, most
      severe first, each backed by concrete evidence; leave out
      low-severity nits. For each, give file:line or the quoted claim, the
      exact failure scenario, and a severity (critical/high/medium/low).
      When a hole is an instance of a pattern, name the class and list
      every instance you found so all of them get fixed. Describe the
      hole; don't fix it or propose rewrites. If you find nothing, say so.
    '';
  };

  skills = ./skills;

  settings = {
    permissions = {
      defaultMode = "default";
      allow = [
        "Bash(gh pr diff:*)"
        "Bash(gh pr view:*)"
        "Bash(gh pr list:*)"
        "Bash(gh pr checks:*)"
        "Bash(gh pr status:*)"
        "Bash(gh issue view:*)"
        "Bash(gh issue list:*)"
        "Bash(gh repo view:*)"
        "Bash(gh run list:*)"
        "Bash(gh run view:*)"
        "Bash(gh workflow list:*)"
        "Bash(gh workflow view:*)"
        "Bash(gh release list:*)"
        "Bash(gh release view:*)"
        "Bash(gh search:*)"
        "Bash(git diff:*)"
        "Bash(git log:*)"
        "Bash(git status:*)"
        "Bash(git show:*)"
        "Bash(poetry run pytest:*)"
        "Bash(nix eval:*)"
        "Bash(nix flake metadata:*)"
        "Bash(nix path-info:*)"
        "Bash(darwin-rebuild --list-generations:*)"
        "Bash(just deploy)"
        "Bash(rex --help)"
        "Bash(rex actions:*)"
        "Bash(rex config check)"
        "Bash(rex window ls:*)"
        "Bash(rex block inspect:*)"
        "Bash(rex session rename:*)"
        "Bash(defaults read *)"
        "Bash(defaults export com.superlogical.rex -)"
        "Skill(commit)"
        "mcp__plugin_hm_memory__qdrant-find"
        "mcp__plugin_hm_memory__qdrant-store"
      ];
      deny = [
        "EnterPlanMode"
        "ExitPlanMode"
        "DesignSync"
        "NotebookEdit"
        "SendMessage"
        "PushNotification"
        "RemoteTrigger"
        "ReportFindings"
        "ScheduleWakeup"
        "CronCreate"
        "CronDelete"
        "CronList"
        "Skill(dataviz)"
        "Skill(update-config)"
        "mcp__computer-use"
      ];
    };

    disableClaudeAiConnectors = true;
    disableRemoteControl = true;
    disableArtifact = true;

    promptCacheTtl = "1h";
    subagentPromptCacheTtl = "1h";

    hooks = {
      PostToolUse = [
        {
          matcher = "Bash";
          hooks = [
            {
              type = "command";
              command = "atuin hook claude-code";
            }
          ];
        }
      ];
      PostToolUseFailure = [
        {
          matcher = "Bash";
          hooks = [
            {
              type = "command";
              command = "atuin hook claude-code";
            }
          ];
        }
      ];
      PreToolUse = [
        {
          matcher = "Bash";
          hooks = [
            {
              type = "command";
              command = "atuin hook claude-code";
            }
          ];
        }
      ];
      SessionStart = [
        {
          matcher = "*";
          hooks = [
            {
              type = "command";
              command = "bash \"$HOME/.claude/hooks/herdr-agent-state.sh\" session";
              timeout = 10;
            }
            {
              type = "command";
              command = "/bin/sh -c 'rex __internal session-start --agent claude 2>/dev/null || true'";
              timeout = 5;
            }
          ];
        }
      ];
    };

    env = {
      CLAUDE_CODE_PLUGIN_DIRS = "~/.claude/mods/cost-ledger";
      CLAUDE_CODE_DISABLE_ADVISOR_TOOL = "1";
      DISABLE_AUTOUPDATER = "1";
    };

    autoCompactWindow = 1000000;

    statusLine = {
      type = "command";
      command = "~/.claude/claude-statusline.nu";
      hideVimModeIndicator = true;
    };

    enabledPlugins = {
      "cc-plugin-you-should-know@builtin" = true;
      "code-review@claude-plugins-official" = true;
      "code-simplifier@claude-plugins-official" = true;
      "csharp-lsp@claude-plugins-official" = true;
      "gopls-lsp@claude-plugins-official" = true;
      "jdtls-lsp@claude-plugins-official" = true;
      "lua-lsp@claude-plugins-official" = true;
      "pyright-lsp@claude-plugins-official" = true;
      "rust-analyzer-lsp@claude-plugins-official" = true;
      "security-guidance@claude-plugins-official" = true;
      "typescript-lsp@claude-plugins-official" = true;
    };

    syntaxHighlightingDisabled = false;
    modelSettings = {
      "claude-sonnet-5-6".effortLevel = "high";
      "claude-sonnet-5-5".effortLevel = "high";
      "claude-haiku-5-5".effortLevel = "high";
      "claude-opus-5-6".effortLevel = "medium";
      "claude-opus-5-5".effortLevel = "medium";
    };
    theme = "custom:rose-pine";
    editorMode = "vim";
    showTurnDuration = false;
    model = "opus";
    fallbackModel = [ "sonnet" ];
    outputStyle = "Concise";
    attribution.commit = "";
  };
}
