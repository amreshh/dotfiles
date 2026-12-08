function az --description "az wrapper: removes SP cert(s) on logout"
    if test "$argv[1]" = logout
        command az logout $argv[2..-1]
        set -l st $status
        set -l pems $HOME/.azure/certs/*.pem
        if set -q pems[1]
            rm -f $pems
        end
        set -e ARM_SUBSCRIPTION_ID
        return $st
    end
    command az $argv
end
