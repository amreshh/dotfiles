function az_sp_login --description "Azure SP login via PEM cert from gopass (persists until 'az logout')"
    if test (count $argv) -lt 1
        echo "Usage: az_sp_login <service-principal-name>" >&2
        return 1
    end
    set -l sp $argv[1]
    set -l base "azure/$sp"
    set -l certdir "$HOME/.azure/certs"
    mkdir -p $certdir
    chmod 700 $certdir
    set -l pem "$certdir/$sp.pem"
    gopass show -o $base/arm_client_certificate >$pem
    chmod 600 $pem
    if test ! -s "$pem"
        echo "Could not read PEM for '$sp' (path: $base/arm_client_certificate)" >&2
        rm -f $pem
        return 1
    end

    set -l sub (gopass show -o $base/arm_subscription_id 2>/dev/null)
    set -l subargs
    if test -n "$sub"
        set subargs --subscription $sub
    else
        set subargs --allow-no-subscriptions
    end

    az login --service-principal \
        --username (gopass show -o $base/arm_client_id) \
        --certificate $pem \
        --tenant (gopass show -o $base/arm_tenant_id) \
        $subargs
    or begin
        echo "az login failed" >&2
        rm -f $pem
        return 1
    end

    if test -n "$sub"
        set -gx ARM_SUBSCRIPTION_ID $sub
        echo "Logged in as $sp via certificate (subscription $sub)"
    else
        set -e ARM_SUBSCRIPTION_ID
        echo "Logged in as $sp via certificate (directory-only, no subscription)"
    end
end
