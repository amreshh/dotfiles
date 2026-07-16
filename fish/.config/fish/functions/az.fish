function az --description "az wrapper: removes SP cert(s) on logout"
    if test "$argv[1]" = logout
        command az logout $argv[2..-1]
        set -l st $status
        rm -f "$HOME/.azure/certs/"*.pem 2>/dev/null
        set -e ARM_SUBSCRIPTION_ID
        return $st
    end
    command az $argv
end
