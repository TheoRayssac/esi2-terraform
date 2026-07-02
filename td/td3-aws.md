# TD 3 — Déploiement AWS

**Durée estimée :** 1h30  
**Objectif :** Déployer une infrastructure AWS complète — VPC, EC2, backend S3.

> **Prérequis :** Variables AWS exportées dans le terminal.
> ```bash
> export AWS_ACCESS_KEY_ID="..."
> export AWS_SECRET_ACCESS_KEY="..."
> export AWS_DEFAULT_REGION="us-east-1"
> ```

---

## Architecture cible

```
Internet
    │
    ▼
Internet Gateway
    │
    ▼
Route Table (0.0.0.0/0 → IGW)
    │
    ▼
Subnet public (10.0.1.0/24)
    │
    ▼
Security Group (port 80 ouvert)
    │
    ▼
EC2 t2.micro (Apache)
    │
    ▼
http://<IP publique>/  →  "Terraform !"
```

State stocké dans S3.

---

## Étape 0 — Bucket S3 pour le state

```bash
# Remplace TONPRENOM par ton prénom en minuscules
aws s3 mb s3://tf-state-formation-TONPRENOM --region us-east-1
aws s3 ls | grep tf-state
```

---

## Étape 1 — Structure du projet

```bash
mkdir td3 && cd td3
touch providers.tf main.tf variables.tf outputs.tf
```

---

## Étape 2 — Providers et Backend

Crée `providers.tf` avec :
- Provider `aws ~> 5.0`
- Backend `s3` pointant vers ton bucket (`key = "td3/terraform.tfstate"`)

```hcl
# providers.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "tf-state-formation-TONPRENOM"  # ← modifier
    key    = "td3/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
}
```

```bash
terraform init
```

---

## Étape 3 — Variables

Crée `variables.tf` avec 5 variables :

| Nom | Type | Default |
|-----|------|---------|
| `aws_region` | `string` | `"us-east-1"` |
| `project_name` | `string` | `"tf-formation"` |
| `vpc_cidr` | `string` | `"10.0.0.0/16"` |
| `public_subnet_cidr` | `string` | `"10.0.1.0/24"` |
| `instance_type` | `string` | `"t2.micro"` |

```hcl
# variables.tf
# à compléter
```

---

## Étape 4 — Réseau

Dans `main.tf`, crée dans l'ordre :

1. Un `locals` avec les tags communs `{ Project = var.project_name, ManagedBy = "Terraform" }`
2. `aws_vpc.main` — CIDR `var.vpc_cidr`, `enable_dns_hostnames = true`
3. `aws_subnet.public` — dans le VPC, CIDR `var.public_subnet_cidr`, `map_public_ip_on_launch = true`
4. `aws_internet_gateway.igw` — attaché au VPC
5. `aws_route_table.public` — avec une route `0.0.0.0/0 → igw`
6. `aws_route_table_association.public` — association subnet ↔ route table

> Utilise `merge(local.tags, { Name = "..." })` pour les tags.

```hcl
# main.tf

locals {
  tags = # à compléter
}

resource "aws_vpc" "main" {
  # à compléter
}

# ... (les 5 autres ressources réseau)
```

```bash
terraform plan   # Vérifier : 5 ressources à créer
terraform apply
```

---

## Étape 5 — Security Group

Ajoute dans `main.tf` un `aws_security_group` nommé `web` :
- `ingress` : port 80, TCP, depuis `0.0.0.0/0`
- `egress` : tout le trafic sortant autorisé (port 0, protocol `"-1"`)

```hcl
resource "aws_security_group" "web" {
  # à compléter
}
```

---

## Étape 6 — Instance EC2

Ajoute dans `main.tf` :

1. Un `data "aws_ami" "amazon_linux"` pour récupérer la dernière Amazon Linux 2 (`owners = ["amazon"]`, filter sur `"amzn2-ami-hvm-*-x86_64-gp2"`)
2. Une `aws_instance` `web` qui :
   - Utilise l'AMI du data source
   - Est dans le subnet public avec le security group web
   - A un `user_data` qui installe et démarre Apache et écrit un `index.html`

```hcl
data "aws_ami" "amazon_linux" {
  # à compléter
}

resource "aws_instance" "web" {
  # à compléter

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl enable httpd
    systemctl start httpd
    echo "<h1>Déployé par Terraform — ${var.project_name}</h1>" > /var/www/html/index.html
  EOF
}
```

---

## Étape 7 — Outputs

Crée `outputs.tf` avec 4 outputs :
- `instance_public_ip`
- `instance_id`
- `web_url` → `"http://${aws_instance.web.public_ip}"`
- `vpc_id`

```hcl
# outputs.tf
# à compléter
```

---

## Étape 8 — Deploy final

```bash
terraform plan
terraform apply

terraform output web_url
# Attendre ~30s le démarrage d'Apache
curl $(terraform output -raw web_url)
```

Tu dois voir : `Déployé par Terraform — tf-formation`

---

## Étape 9 — Explorer le state distant

```bash
aws s3 ls s3://tf-state-formation-TONPRENOM/td3/
aws s3 cp s3://tf-state-formation-TONPRENOM/td3/terraform.tfstate /tmp/state.json
cat /tmp/state.json | python3 -m json.tool | head -50
```

---

## Étape 10 — Modifier l'infrastructure

Modifie le message dans `user_data` (remplace `v1` par `v2`).

```bash
terraform plan   # Que dit Terraform ? Pourquoi "forces replacement" ?
terraform apply
```

> **Observation :** `user_data` force la recréation de l'instance (nouvelle IP !).

---

## Nettoyage — IMPORTANT

```bash
terraform destroy
```

Vérifie dans la console AWS que les ressources sont bien supprimées.

---

## Bonus 1 — Workspaces

```bash
terraform workspace new staging
terraform workspace list
terraform apply -var="project_name=tf-staging"
terraform workspace select default
terraform output web_url
```

---

## Bonus 2 — Extraire en modules

Refactorise la configuration : réseau dans `modules/network`, EC2 dans `modules/ec2`.

```hcl
module "network" {
  source      = "./modules/network"
  project     = var.project_name
  vpc_cidr    = var.vpc_cidr
  subnet_cidr = var.public_subnet_cidr
  region      = var.aws_region
}

module "web" {
  source        = "./modules/ec2"
  project       = var.project_name
  subnet_id     = module.network.public_subnet_id
  vpc_id        = module.network.vpc_id
  instance_type = var.instance_type
}
```
