package org.otms

class EnvConfig implements Serializable {
    static final List<String> ALLOWED_ENVS    = ['dev', 'staging', 'prod']
    static final List<String> ALLOWED_ACTIONS = ['apply', 'destroy', 'deploy-only']

    static void validate(String env, String action) {
        if (!ALLOWED_ENVS.contains(env)) {
            error("Invalid environment '${env}'. Allowed: ${ALLOWED_ENVS.join(', ')}")
        }
        if (!ALLOWED_ACTIONS.contains(action)) {
            error("Invalid action '${action}'. Allowed: ${ALLOWED_ACTIONS.join(', ')}")
        }
    }

    static boolean requiresApproval(String env, String action) {
        return env == 'prod' || action == 'destroy'
    }
}

