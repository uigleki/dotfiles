{
  homeManager.modules.base.programs.fzf = {
    enable = true;

    changeDirWidget.options = [
      "--walker=dir"
      "--preview='eza --tree --classify --level=2 --color=always {}'"
    ];

    defaultCommand = "fd --type file";

    fileWidget.options = [
      "--walker=file"
      "--preview='bat --color=always --style=numbers --line-range=:100 {}'"
    ];
  };
}
