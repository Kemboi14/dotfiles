function v --description "Jump to a project with zoxide and open it in an editor (code)"
    if test (count $argv) -gt 0
        z $argv; or return 1
    end
    if command -q code
        code .
        return
    end
    if command -q code-oss
        code-oss .
        return
    end
    $EDITOR .
end
