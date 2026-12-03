function devinit --description 'Create a direnv-backed Nix dev shell here from a template in ~/.config/home-manager/templates'
    set -l tpl (string lower -- "$argv[1]")
    if test -z "$tpl"
        echo "usage: devinit <template>"
        nix flake show dev 2>/dev/null | string match -r 'template.*'
        return 1
    end
    nix flake init -t "dev#$tpl"; or return 1
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1
        # flakes only see files git knows about
        git add -N flake.nix .envrc
    end
    # Lock now (same nixpkgs as home-manager, so usually no download)
    nix flake lock; or return 1
    git rev-parse --is-inside-work-tree >/dev/null 2>&1; and git add -N flake.lock
    direnv allow
end
