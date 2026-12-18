# 旧stateの利用者は実体を削除せず、デモの管理対象から外す。
removed {
  from = auth0_user.test_user
  lifecycle {
    destroy = false
  }
}

# このデモだけの対応表。本人のプロフィールや他のAPIの権限は参照しない。
locals {
  mcp_departments = {
    (sha256(var.shared_user_ids.gouki)) = "finance"
    (sha256(var.shared_user_ids.cammy)) = "marketing"
    (sha256(var.shared_user_ids.vega))  = "none"
  }
}
