function ssh --description 'kitty ssh kitten, sauf pour HAOS (rootfs en lecture seule)'
    if contains -- homeassistant $argv
        command ssh $argv
    else
        kitty +kitten ssh $argv
    end
end
