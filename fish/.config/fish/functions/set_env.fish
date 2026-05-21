function set_env --description "Sets the variables for the specified environment"
    switch $argv[1]
        case dev
            set -gx TF_WORKSPACE dev
            set -gx KUBECONFIG ~/.kube/dev_config
            set -gx TALOSCONFIG ~/.talos/dev_config
        case prd
            set -gx TF_WORKSPACE prd
            set -gx KUBECONFIG ~/.kube/prd_config
            set -gx TALOSCONFIG ~/.talos/prd_config
        case '*'
            echo "Usage: set_env [dev|prd]" >&2
            return 1
    end
end
