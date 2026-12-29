# The Amplify branch is a placeholder created in the console and stays there between stage
# recreations, so every apply adopts it instead of creating it. No-op once it is in the state.
import {
  for_each = var.amplify_app_id == null ? toset([]) : toset(["${var.amplify_app_id}/${var.frontend_branch}"])

  to = module.frontend[0].aws_amplify_branch.this
  id = each.value
}
