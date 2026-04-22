resource "vkcs_networking_secgroup" "web" {
  name        = "my_service"
  description = "Allow HTTP ingress on port 80"
}

resource "vkcs_networking_secgroup_rule" "http_ingress" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = vkcs_networking_secgroup.web.id
}

resource "vkcs_networking_secgroup_rule" "ssh_ingress" {
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = vkcs_networking_secgroup.web.id
}
