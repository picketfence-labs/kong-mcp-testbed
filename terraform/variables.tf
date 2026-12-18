variable "auth0_domain" {
  description = "Auth0テナントのドメイン (例: dev-xxxxxxx.us.auth0.com)。手動で作成したテナントのものを指定。"
  type        = string
}

variable "auth0_terraform_client_id" {
  description = "Terraformが利用するM2Mアプリケーション(Management API権限付与済み)のClient ID。Auth0ダッシュボードで手動作成したものを指定。"
  type        = string
}

variable "auth0_terraform_client_secret" {
  description = "上記M2MアプリケーションのClient Secret。"
  type        = string
  sensitive   = true
}

variable "mcp_resource_identifier" {
  description = "MCPのresource識別子(=Auth0 APIのidentifier=アクセストークンのaudience)。Kong側 ai-mcp-oauth2 プラグインの config.resource と完全に一致させること。"
  type        = string
  default     = "http://localhost:8000/accounts/mcp"
}

variable "custom_claim_namespace" {
  description = "departmentカスタムクレームのネームスペース付きキー。OIDC仕様上、標準クレーム以外は絶対URIでの名前空間指定が必須。Kong側 access_token_claim_field の参照先と一致させること。"
  type        = string
  default     = "https://kong-mcp-testbed.example/department"
}

variable "mcp_inspector_callback_urls" {
  description = "MCP InspectorのOAuthコールバックURL一覧。"
  type        = list(string)
  default = [
    "http://localhost:6274/oauth/callback",
    "http://localhost:6274/oauth/callback/debug",
  ]
}

variable "shared_user_ids" {
  description = "既存の共通DBユーザー3人のAuth0 user_id。テナント管理元で本人とIDの対応を照合して渡す。"
  type = object({
    gouki = string
    cammy = string
    vega  = string
  })
  nullable = false

  validation {
    condition = (
      length(distinct(values(var.shared_user_ids))) == 3 &&
      alltrue([for id in values(var.shared_user_ids) : can(regex("^auth0[|][a-zA-Z0-9_-]+$", id))])
    )
    error_message = "DBユーザーごとに異なるAuth0 IDが必要です。"
  }
}
