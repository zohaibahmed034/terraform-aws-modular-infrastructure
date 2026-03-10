# Production Environment Outputs

output "prod_web_servers_info" {
  description = "Production web servers information"
  value = {
    web_server_1 = {
      instance_id = module.prod_web_server_1.instance_id
      public_ip   = module.prod_web_server_1.public_ip
      private_ip  = module.prod_web_server_1.private_ip
    }
    web_server_2 = {
      instance_id = module.prod_web_server_2.instance_id
      public_ip   = module.prod_web_server_2.public_ip
      private_ip  = module.prod_web_server_2.private_ip
    }
  }
}

output "prod_db_server_info" {
  description = "Production database server information"
  value = {
    instance_id = module.prod_db_server.instance_id
    public_ip   = module.prod_db_server.public_ip
    private_ip  = module.prod_db_server.private_ip
  }
}

output "prod_environment_summary" {
  description = "Summary of production environment"
  value = {
    web_server_1_url = "http://${module.prod_web_server_1.public_ip}"
    web_server_2_url = "http://${module.prod_web_server_2.public_ip}"
    total_instances  = 3
    environment      = "production"
  }
}
