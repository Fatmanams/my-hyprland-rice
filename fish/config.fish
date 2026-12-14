set -g fish_greeting

# PATH lives here, not in fish_variables (which is git-ignored machine state).
# -g keeps it per-session instead of writing into fish_variables.
fish_add_path -g "$HOME/.local/bin"
fish_add_path -g "$HOME/.cargo/bin"
fish_add_path -g "$HOME/.luarocks/bin"
fish_add_path -g "$HOME/.npm-global/bin"

if status is-interactive
    #fastfetch
    # Commands to run in interactive sessions can go here
end

# Machine-specific settings and anything secret (for example MYSQL_URL for
# nvim's Dadbod) go in ~/.config/fish/conf.d/local.fish. Fish loads conf.d
# automatically and .gitignore keeps that file out of the repo.

# Starship prompt
if status is-interactive
    starship init fish | source
end
