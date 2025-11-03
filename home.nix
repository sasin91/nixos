{ config, pkgs, ... }:

{
  home.username = "lotd";
  home.homeDirectory = "/home/lotd";

  programs.git.enable = true;
  programs.git.userName = "lotd";
  programs.git.userEmail = "jonas.kerwin.hansen@gmail.com";

  programs.zsh.enable = true;
  programs.zsh.oh-my-zsh.enable = true;
  programs.zsh.oh-my-zsh.theme = "robbyrussell";
  programs.zsh.oh-my-zsh.plugins = [ "git" "docker" "composer" ];

  programs.neovim.enable = true;
  programs.neovim.vimAlias = true;
  programs.neovim.extraConfig = ''
    set number
    syntax on
    set hlsearch
  '';

  home.packages = with pkgs; [
    htop fzf ripgrep fd tree bat jq tmux
  ];

  home.file.".envrc".text = "use flake";

  home.sessionVariables = {
    EDITOR = "nvim";
    SHELL = "zsh";
    # Cold storage, doesn't need high iops
    PROJECTS_DIR = "/home/lotd/Projects";
    # Hot storage, compiled and ton of tiny files
    CODE_DIR = "/home/lotd/Code";
  };

  home.stateVersion = "25.05";
}
