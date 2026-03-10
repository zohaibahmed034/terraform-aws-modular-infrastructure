# Test Environment Outputs

output "test_web_server_info" {
  description = "Test web server information"
  value = {
    instance_id = module.test_web_server.instance_id
    public_ip   = module.test_web_server.public_ip
    private_ip  = module.test_web_server.private_ip
    web_url     = "http://${module.test_web_server.public_ip}"
  }
}

output "test_app_server_info" {
  description = "Test application server information"
  value = {
    instance_id = module.test_app_server.instance_id
    public_ip   = module.test_app_server.public_ip
    private_ip  = module.test_app_server.private_ip
    app_url     = "http://${module.test_app_server.public_ip}:3000"
  }
}

output "test_environment_summary" {
  description = "Summary of test environment"
  value = {
    web_server_url = "http://${module.test_web_server.public_ip}"
    app_server_url = "http://${module.test_app_server.public_ip}:3000"
    total_instances = 2
    environment     = "test"
  }
}
