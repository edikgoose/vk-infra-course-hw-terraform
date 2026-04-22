# HW-10: Terraform — Balanced Web Infrastructure on VK Cloud

Terraform configuration that provisions a load-balanced nginx cluster on VK Cloud using the `vkcs` provider.

## Architecture

```
Internet
   │
   ▼
Floating IP (associated_fip)
   │
   ▼
Load Balancer (test-lb)
  ├── Listener: test-http  (HTTP :80)
  ├── Pool: test-pool  (ROUND_ROBIN)
  │     ├── Member 1 → test-port-0 → test-vm-1 (nginx "VM 1")
  │     ├── Member 2 → test-port-1 → test-vm-2 (nginx "VM 2")
  │     └── Health monitor (HTTP GET /)
  └── VIP port (auto-created, in test-subnet)
         │
         ▼
   Private network (test-network / test-subnet 192.168.100.0/24)
         │
         ▼
   Router (test-router) → internet
```

**Resources created:**

| Resource | Name | Notes |
|---|---|---|
| Network | test-network | Private network |
| Subnet | test-subnet | 192.168.100.0/24 |
| Router | test-router | Connected to internet |
| Security Group | my_service | Ingress TCP 80, TCP 22 |
| Ports | test-port-0..N | One per VM, count-driven |
| Instances | test-vm-1..N | nginx via cloud-init, count-driven |
| Load Balancer | test-lb | Octavia (HTTP ROUND_ROBIN) |
| Floating IP | associated_fip | Bound to LB VIP port |

## Prerequisites

- Terraform ≥ 1.3 (install from [VK Cloud mirror](https://cloud.vk.com/docs/ru/tools-for-using-services/terraform/quick-start))
- VK Cloud account

### One-time setup: Terraform mirror

1. Go to VK Cloud console → **Project settings** → **Terraform** tab
2. Download `vkcs_provider.tf` and `terraform.rc`
3. On Linux/macOS, rename and place the mirror config:
   ```bash
   mv terraform.rc ~/.terraformrc
   ```

## Deployment

1. **Clone the repository:**

   ```bash
   git clone <repo-url>
   cd hw-10-terraform
   ```

2. **Create `terraform.tfvars` with your password:**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars and set: password = "your_password"
   ```

   Or use an environment variable:
   ```bash
   export TF_VAR_password="your_vk_cloud_password"
   ```

3. **Initialize Terraform:**

   ```bash
   terraform init
   ```

4. **Review the plan:**

   ```bash
   terraform plan
   ```

5. **Apply:**

   ```bash
   terraform apply
   ```

6. **Test load balancing** (wait ~2 min for nginx to start):

   ```bash
   FLOATING_IP=$(terraform output -raw floating_ip)
   for i in $(seq 1 6); do curl -s http://$FLOATING_IP; done
   ```

   You should see responses alternating between "VM 1" and "VM 2".

7. **Destroy all resources:**

   ```bash
   terraform destroy
   ```

## Variables

| Variable | Default | Description |
|---|---|---|
| `vm_count` | `2` | Number of VMs (increase to scale out) |
| `image_name` | `Ubuntu-22.04-202305` | OS image name |
| `flavor_name` | `Basic-1-2-20` | Compute flavor |
| `availability_zone` | `GZ1` | Availability zone |
| `volume_size` | `10` | Root disk size (GB) |
| `volume_type` | `ceph-ssd` | Root disk type |
| `external_network_name` | `internet` | External network for router and FIP |
| `private_network_cidr` | `192.168.100.0/24` | Private subnet CIDR |
| `prefix` | `test` | Prefix for all resource names |
| `password` | — | VK Cloud password (**required**, no default) |

## Outputs

| Output | Description |
|---|---|
| `floating_ip` | Public IP to reach the load balancer |
| `lb_vip_address` | Private VIP address of the LB |
| `vm_private_ips` | List of private IPs of the VMs |
