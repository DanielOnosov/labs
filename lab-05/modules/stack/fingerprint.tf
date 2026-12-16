# Bonus · the plan knew before the deploy did.
#
# The same configuration hash app.py serves on /ready, computed by Terraform
# from the values it is about to hand the containers. Built exactly the way
# app.py builds it:
#   - a secret enters as fingerprint(value): sha256 hex, first 12 characters,
#     and "unset" when empty
#   - the material is JSON with sorted keys and no spaces (jsonencode does both,
#     like json.dumps(sort_keys=True, separators=(",", ":")))
#   - the hash is sha256 hex of that JSON, first 16 characters
# APP_ENV is deliberately not in it, as in app.py.
locals {
  fingerprints = {
    app_secret = var.app_secret == "" ? "unset" : substr(sha256(var.app_secret), 0, 12)
    database   = substr(sha256(local.database_url), 0, 12)
  }

  config_hash = substr(sha256(jsonencode({
    app_secret    = local.fingerprints.app_secret
    cat_greeting  = var.cat_greeting
    cats_per_page = var.cats_per_page
    database      = local.fingerprints.database
    log_level     = var.log_level
  })), 0, 16)
}
