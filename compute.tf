data "vkcs_images_image" "ubuntu" {
  visibility  = "public"
  default     = true
  most_recent = true
  properties = {
    mcs_os_distro  = var.image_os_distro
    mcs_os_version = var.image_os_version
  }
}

resource "vkcs_compute_instance" "vm" {
  count             = var.vm_count
  name              = "${var.prefix}-vm-${count.index + 1}"
  flavor_name       = var.flavor_name
  availability_zone = var.availability_zone

  block_device {
    source_type           = "image"
    uuid                  = data.vkcs_images_image.ubuntu.id
    destination_type      = "volume"
    volume_size           = var.volume_size
    volume_type           = var.volume_type
    delete_on_termination = true
  }

  network {
    port = vkcs_networking_port.vm_port[count.index].id
  }

  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    vm_number = count.index + 1
  })

  depends_on = [vkcs_networking_router_interface.router_interface]
}
