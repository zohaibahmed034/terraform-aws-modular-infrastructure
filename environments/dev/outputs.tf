# Development Environment Outputs

output "dev_web_server_info" {
  description = "Development web server information"
  value = {
    instance_id = module.dev_web_server.instance_id
    public_ip   = module.dev_web_server.public_ip
    private_ip  = module.dev_web_server.private_ip
    public_dns  = module.dev_web_server.public_dns
  }
}

output "dev_db_server_info" {
  description = "Development database server information"
  value = {
    instance_id = module.dev_db_server.instance_id
    public_ip   = module.dev_db_server.public_ip
    private_ip  = module.dev_db_server.private_ip
    public_dns  = module.dev_db_server.public_dns
  }
}

output "dev_environment_summary" {
  description = "Summary of development environment"
  value = {
    web_server_url = "http://${module.dev_web_server.public_ip}"
    total_instances = 2
    environment     = "development"
  }
}
