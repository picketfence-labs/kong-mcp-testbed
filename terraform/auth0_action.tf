resource "auth0_action" "add_department_claim" {
  name    = "add-department-claim"
  runtime = "node18"
  deploy  = true

  supported_triggers {
    id      = "post-login"
    version = "v3"
  }

  code = <<-EOT
    const { createHash } = require("crypto");
    const departments = ${jsonencode(local.mcp_departments)};

    exports.onExecutePostLogin = async (event, api) => {
      if (event.client?.client_id !== ${jsonencode(auth0_client.mcp_inspector.client_id)} ||
          event.resource_server?.identifier !== ${jsonencode(auth0_resource_server.mcp_api.identifier)}) {
        return;
      }
      const subject = event.user?.user_id;
      if (!subject) return;
      const key = createHash("sha256").update(subject).digest("hex");
      const department = departments[key];
      if (department) {
        api.accessToken.setCustomClaim(${jsonencode(var.custom_claim_namespace)}, department);
      }
    };
  EOT
}

resource "auth0_trigger_actions" "post_login_flow" {
  trigger = "post-login"

  actions {
    id           = auth0_action.add_department_claim.id
    display_name = auth0_action.add_department_claim.name
  }
}
