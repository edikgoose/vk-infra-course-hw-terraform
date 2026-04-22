data "vkcs_networking_network" "external" {
  name = var.external_network_name
}

resource "vkcs_networking_network" "private" {
  name = "${var.prefix}-network"
}

resource "vkcs_networking_subnet" "private" {
  name            = "${var.prefix}-subnet"
  network_id      = vkcs_networking_network.private.id
  cidr            = var.private_network_cidr
  dns_nameservers = ["8.8.8.8", "8.8.4.4"]
}

resource "vkcs_networking_router" "router" {
  name                = "${var.prefix}-router"
  external_network_id = data.vkcs_networking_network.external.id
}

resource "vkcs_networking_router_interface" "router_interface" {
  router_id = vkcs_networking_router.router.id
  subnet_id = vkcs_networking_subnet.private.id
}

resource "vkcs_networking_port" "vm_port" {
  count      = var.vm_count
  name       = "${var.prefix}-port-${count.index}"
  network_id = vkcs_networking_network.private.id

  fixed_ip {
    subnet_id = vkcs_networking_subnet.private.id
  }

  # Required for explicit security group management
  full_security_groups_control = true
  security_group_ids           = [vkcs_networking_secgroup.web.id]
}
