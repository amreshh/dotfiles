complete -c az_sp_login -f -a '(gopass ls --flat azure/ 2>/dev/null | string replace -rf "^azure/([^/]+)/.*" "\$1" | sort -u)'
