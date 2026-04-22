resource "vkcs_lb_loadbalancer" "lb" {
  name          = "${var.prefix}-lb"
  vip_subnet_id = vkcs_networking_subnet.private.id
}

resource "vkcs_lb_listener" "http" {
  name            = "${var.prefix}-http"
  protocol        = "HTTP"
  protocol_port   = 80
  loadbalancer_id = vkcs_lb_loadbalancer.lb.id
}

resource "vkcs_lb_pool" "pool" {
  name        = "${var.prefix}-pool"
  protocol    = "HTTP"
  lb_method   = "ROUND_ROBIN"
  listener_id = vkcs_lb_listener.http.id
}

resource "vkcs_lb_monitor" "healthmon" {
  pool_id        = vkcs_lb_pool.pool.id
  type           = "HTTP"
  delay          = 10
  timeout        = 5
  max_retries    = 3
  url_path       = "/"
  http_method    = "GET"
  expected_codes = "200"
}

resource "vkcs_lb_member" "member" {
  count         = var.vm_count
  pool_id       = vkcs_lb_pool.pool.id
  address       = vkcs_networking_port.vm_port[count.index].all_fixed_ips[0]
  protocol_port = 80
  subnet_id     = vkcs_networking_subnet.private.id

  depends_on = [vkcs_compute_instance.vm]
}

# vip_port_id is auto-created by the LB and exported as a computed attribute
resource "vkcs_networking_floatingip" "lb_fip" {
  pool    = var.external_network_name
  port_id = vkcs_lb_loadbalancer.lb.vip_port_id
}
