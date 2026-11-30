{ config, pkgs, ... }:
{
  imports = [
    ./extras.nix
    ./neovim.nix
  ];

  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    # CLI
    fd
    ripgrep
    jq
    yq-go
    curl
    wget
    unzip
    gnumake
    htop
    btop
    tree-sitter

    # Kubernetes
    kubectl
    kubectx
    kubernetes-helm
    helmfile
    kustomize
    k9s
    stern
    kind
    kubeconform
    kubebuilder

    # Conteneurs
    colima
    docker-client
    docker-compose
    lazydocker

    # IaC, sécurité, CI
    opentofu
    ansible
    vault
    trivy
    act
    cue

    # Go
    go
    gopls
    gotools
    go-tools
    delve
    pprof

    # Autres langages
    nodejs_22
    python3
    rustup
    lua
    stylua

    # Divers
    gh
    graphviz
    markdownlint-cli
    mongosh
    nixd
    nixfmt

    # Réseau
    nmap
    mtr
    ipcalc
    dnsutils
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/go/bin"
    "$HOME/.cargo/bin"
  ];

  home.sessionVariables = {
    GOPATH = "$HOME/go";
    KUBECONFIG = "$HOME/.kube/config";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons";
      ll = "eza -l --icons";
      la = "eza -la --icons";
      cat = "bat";

      g = "git";
      gs = "git status";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
      gl = "git log --oneline --graph";

      k = "kubectl";
      kgp = "kubectl get pods";
      kgs = "kubectl get services";
      kgd = "kubectl get deployments";
      kctx = "kubectx";
      kns = "kubens";

      d = "docker";
      dc = "docker-compose";
      ld = "lazydocker";

      tf = "tofu";

      ".." = "cd ..";
      "..." = "cd ../..";
    };

    initContent = ''
      source <(kubectl completion zsh)

      mkcd() { mkdir -p "$1" && cd "$1" }

      gco() {
        local branch
        branch=$(git branch -a | fzf | tr -d '[:space:]' | sed 's/remotes\/origin\///')
        [[ -n "$branch" ]] && git checkout "$branch"
      }

      klogs() {
        local selection
        selection=$(kubectl get pods --all-namespaces | fzf | awk '{print "-n "$1" "$2}')
        [[ -n "$selection" ]] && kubectl logs -f $selection
      }

      port() { lsof -i :"$1" }
    '';

    history = {
      size = 10000;
      ignoreDups = true;
      share = true;
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[✗](bold red)";
      };
      package.disabled = true;
      directory.truncation_length = 4;
      cmd_duration = {
        min_time = 2000;
        style = "bold italic red";
      };
      docker_context.symbol = "🐋 ";
      git_commit.commit_hash_length = 4;
      git_status = {
        conflicted = "🏳";
        ahead = "🏎💨";
        behind = "😰";
        diverged = "😵";
        untracked = "🤷";
        stashed = "📦";
        modified = "📝";
        renamed = "👅";
        deleted = "🗑";
      };
      kubernetes = {
        disabled = false;
        symbol = "⛵ ";
        style = "dimmed green";
        contexts = [
          {
            context_pattern = "dev.local.cluster.k8s";
            context_alias = "dev";
          }
        ];
      };
      memory_usage = {
        disabled = false;
        threshold = -1;
        symbol = " ";
        style = "bold dimmed green";
      };
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "fallmor";
        email = "38078533+fallmor@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      core.editor = "nvim";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
    };
  };

  programs.fzf = {
    enable = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    defaultOptions = [
      "--height 40%"
      "--layout=reverse"
      "--border"
    ];
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.eza = {
    enable = true;
    git = true;
    icons = "auto";
  };

  programs.bat = {
    enable = true;
    config.theme = "TwoDark";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.lazygit = {
    enable = true;
    settings.git.paging = {
      colorArg = "always";
      pager = "delta --dark --paging=never";
    };
  };

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    mouse = true;
    keyMode = "vi";
    baseIndex = 1;
    historyLimit = 10000;
    escapeTime = 0;
    extraConfig = ''
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      set -g renumber-windows on
      set -ga terminal-overrides ",xterm-256color:Tc"
    '';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
      ServerAliveInterval = 60;
    };
  };

  xdg.configFile."zed/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/home/zed-settings.json";

  xdg.configFile."ghostty/config".text = ''
    font-family = "JetBrainsMono Nerd Font"
    font-size = 13
    window-padding-x = 10
    window-padding-y = 10
    background = #1a1b26
    foreground = #c0caf5
  '';
}
