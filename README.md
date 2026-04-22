# ДЗ-10: Terraform — балансировка нагрузки на VK Cloud

Разворачиваем веб-инфраструктуру через Terraform: приватная сеть, две виртуалки с nginx, балансировщик и плавающий IP.

## Схема

```mermaid
flowchart TD
    User(["👤 Пользователь"])
    FIP["Floating IP\nassociated_fip"]
    LB["Load Balancer\ntest-lb"]
    Listener["Listener\ntest-http :80"]
    Pool["Pool\ntest-pool\nROUND_ROBIN"]
    HM["Health Monitor\nHTTP GET /"]
    M1["Member 1"]
    M2["Member 2"]
    Port0["Port\ntest-port-0"]
    Port1["Port\ntest-port-1"]
    SG["Security Group\nmy_service\ntcp:80, tcp:22"]
    VM1["VM\ntest-vm-1\nnginx — VM 1"]
    VM2["VM\ntest-vm-2\nnginx — VM 2"]
    Subnet["Subnet\ntest-subnet\n192.168.100.0/24"]
    Network["Network\ntest-network"]
    Router["Router\ntest-router"]
    Internet[("🌐 internet")]

    User -->|curl| FIP
    FIP --> LB
    LB --> Listener
    Listener --> Pool
    Pool --> HM
    Pool --> M1
    Pool --> M2
    M1 --> Port0
    M2 --> Port1
    Port0 --- SG
    Port1 --- SG
    Port0 --> VM1
    Port1 --> VM2
    Port0 & Port1 --> Subnet
    Subnet --> Network
    Network --> Router
    Router --> Internet
```

## Что создаётся

| Ресурс | Имя | Описание |
|---|---|---|
| Сеть | test-network | Приватная сеть для ВМ и LB |
| Подсеть | test-subnet | 192.168.100.0/24 |
| Роутер | test-router | Подключён к internet |
| Security Group | my_service | Ingress TCP 80 и 22 |
| Порты | test-port-0..N | По одному на каждую ВМ |
| Виртуальные машины | test-vm-1..N | Ubuntu + nginx через cloud-init |
| Балансировщик | test-lb | HTTP, ROUND_ROBIN |
| Floating IP | associated_fip | Привязан к VIP-порту LB |

## Как запустить

Нужен Terraform ≥ 1.3 и настроенный `.terraformrc` с зеркалом VK Cloud (скачивается из личного кабинета).

**1. Клонируем репо:**
```bash
git clone <repo-url>
cd hw-10-terraform
```

**2. Создаём файл с паролем:**
```bash
cp terraform.tfvars.example terraform.tfvars
# вписываем: password = "ваш_пароль"
```

**3. Инициализируем и применяем:**
```bash
terraform init
terraform apply
```

**4. Проверяем балансировку** (nginx стартует через ~2 минуты после apply):
```bash
for i in $(seq 1 6); do curl -s http://$(terraform output -raw floating_ip); done
```

Ответы должны чередоваться между `VM 1` и `VM 2`.

**5. Удаляем всё:**
```bash
terraform destroy
```

## Переменные

| Переменная | По умолчанию | Описание |
|---|---|---|
| `password` | — | Пароль VK Cloud (обязательно) |
| `vm_count` | `2` | Количество ВМ — меняй одной цифрой |
| `flavor_name` | `Basic-1-2-20` | Флейвор виртуалок |
| `availability_zone` | `GZ1` | Зона доступности |
| `volume_size` | `10` | Размер диска (ГБ) |
| `prefix` | `test` | Префикс для имён всех ресурсов |

## Outputs

После apply Terraform выведет:

```
floating_ip    = "xx.xx.xx.xx"   # сюда делаем curl
lb_vip_address = "192.168.100.x" # приватный VIP балансировщика
vm_private_ips = ["192.168.100.x", "192.168.100.x"]
```
