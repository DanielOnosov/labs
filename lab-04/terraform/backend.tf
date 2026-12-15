terraform {
  # State lives on the course server, not on the runner. The credential is NOT here:
  # the pipeline mints this run's OIDC token and passes it as TF_HTTP_PASSWORD.
  backend "http" {
    address        = "https://grizik.tech/tfstate/DanielOnosov/lab-04"
    lock_address   = "https://grizik.tech/tfstate/DanielOnosov/lab-04/lock"
    unlock_address = "https://grizik.tech/tfstate/DanielOnosov/lab-04/lock"
    lock_method    = "POST" # the defaults are LOCK/UNLOCK, which this server answers 405 to
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}
