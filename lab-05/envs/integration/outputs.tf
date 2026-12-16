output "copies" {
  value = module.stack.copies
}
output "config_hash" {
  description = "Compare with the other environment's before applying: equal means one environment wearing two names."
  value       = module.stack.config_hash
}
