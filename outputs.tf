output "floating_ip" {
  description = "Floating IP address of the load balancer (use for curl test)"
  value       = vkcs_networking_floatingip.lb_fip.address
}

output "lb_vip_address" {
  description = "Load balancer VIP address (private)"
  value       = vkcs_lb_loadbalancer.lb.vip_address
}

output "vm_private_ips" {
  description = "Private IP addresses of the virtual machines"
  value       = [for port in vkcs_networking_port.vm_port : port.all_fixed_ips[0]]
}
