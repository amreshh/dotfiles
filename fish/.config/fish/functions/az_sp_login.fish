function az_sp_login --description "Azure SP login via PEM cert from pass (persists until 'az logout')"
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

    pass show $base/arm_client_certificate >$pem
    chmod 600 $pem
    if test ! -s "$pem"
        echo "Could not read PEM for '$sp' (path: $base/arm_client_certificate)" >&2
        rm -f $pem
        return 1
    end

    az login --service-principal \
        --username (pass show $base/arm_client_id) \
        --certificate $pem \
        --tenant (pass show $base/arm_tenant_id) \
        --subscription (pass show $base/arm_subscription_id)
    or begin
        echo "az login failed" >&2
        rm -f $pem
        return 1
    end

    set -gx ARM_SUBSCRIPTION_ID (pass show $base/arm_subscription_id)
    echo "Logged in as $sp via certificate (cert at $pem, removed on 'az logout')"
end
