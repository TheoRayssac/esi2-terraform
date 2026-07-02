---
marp: true
theme: default
paginate: true
backgroundColor: #1a1a2e
color: #eaeaea
style: |
  section {
    font-family: 'Segoe UI', sans-serif;
    padding: 50px 60px;
  }
  h1 {
    color: #7c3aed;
    font-size: 2em;
    border-bottom: 2px solid #7c3aed;
    padding-bottom: 10px;
  }
  h2 {
    color: #a78bfa;
    font-size: 1.4em;
  }
  code {
    background: #2d2d4e;
    border-radius: 4px;
    padding: 2px 6px;
    color: #a78bfa;
  }
  pre {
    background: #2d2d4e;
    border-left: 4px solid #7c3aed;
    border-radius: 6px;
  }
  pre code {
    background: transparent;
    padding: 0;
    color: #eaeaea !important;
  }
  pre code span {
    color: #eaeaea !important;
  }
  table {
    width: 100%;
    border-collapse: collapse;
  }
  th {
    background: #7c3aed;
    color: #ffffff;
    padding: 10px 16px;
  }
  td {
    color: #eaeaea !important;
    padding: 10px 16px;
    border-bottom: 1px solid #3d3d6e;
    background: #16162e;
  }
  tr:nth-child(even) td {
    background: #22223e;
  }
  .highlight {
    color: #7c3aed;
    font-weight: bold;
  }
  section.title {
    display: flex;
    flex-direction: column;
    justify-content: center;
    text-align: center;
    background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
  }
  section.title h1 {
    font-size: 2.8em;
    border: none;
  }
  section.title p {
    font-size: 1.1em;
    color: #a78bfa;
  }
---

<!-- _class: title -->

# Terraform

## Infrastructure as Code

---

# Programme du jour

| Horaire       | Contenu                              |
| ------------- | ------------------------------------ |
| 09h00 – 10h30 | Concepts fondamentaux + premiers pas |
| 10h30 – 10h45 | ☕ Pause                             |
| 10h45 – 12h15 | State, Variables, Outputs + **TD 1** |
| 12h30 – 13h30 | 🍽️ Déjeuner                          |
| 13h30 – 15h00 | Modules + **TD 2**                   |
| 15h00 – 15h15 | ☕ Pause                             |
| 15h00 – 17h00 | Déploiement AWS + \*_TD 3/4_         |

---

<!-- _class: title -->

# Partie 1

## Concepts fondamentaux

---

# Qu'est-ce que l'Infrastructure as Code ?

Gérer son infrastructure comme on gère du code source.

- **Déclaratif** — on décrit l'état souhaité, pas les étapes
- **Versionnable** — git, PR, review
- **Reproductible** — même config = même résultat
- **Automatisable** — CI/CD, pipelines

---

# Terraform vs les alternatives

| Outil          | Portée         | Style                  |
| -------------- | -------------- | ---------------------- |
| **Terraform**  | Multi-cloud    | Déclaratif (HCL)       |
| CloudFormation | AWS uniquement | Déclaratif (YAML/JSON) |
| Ansible        | Config + infra | Procédural             |
| Pulumi         | Multi-cloud    | Code (Python, JS...)   |

→ Terraform = standard de facto multi-cloud

---

# Comment fonctionne Terraform ?

```
Code HCL  →  terraform plan  →  terraform apply  →  Infrastructure réelle
              (diff)              (création)
```

Terraform maintient un **state** : la représentation de ce qui existe réellement.

---

# Les 4 commandes essentielles

```bash
terraform init      # Télécharge les providers, initialise le backend

terraform plan      # Calcule les changements à effectuer (dry-run)

terraform apply     # Applique les changements

terraform destroy   # Détruit toute l'infrastructure
```

---

# Structure d'un projet Terraform

```
mon-projet/
├── main.tf           # Ressources principales
├── variables.tf      # Déclaration des variables
├── outputs.tf        # Valeurs exportées
├── providers.tf      # Configuration des providers
└── terraform.tfvars  # Valeurs des variables (ne pas committer !)
```

Tout fichier `.tf` dans un dossier = même configuration.

---

# Le langage HCL

**HashiCorp Configuration Language** — déclaratif, lisible.

```hcl
resource "aws_instance" "web" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  tags = {
    Name = "mon-serveur"
  }
}
```

```
resource  "type_ressource"  "nom_local" {
  argument = valeur
}
```

---

# Les Providers

Un provider = un plugin qui sait parler à une API.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
```

`terraform init` télécharge le provider dans `.terraform/`.

---

# Le fichier .terraform.lock.hcl

Généré automatiquement par `terraform init`.

- **Verrouille les versions** des providers utilisés
- Doit être **commité** dans git
- Garantit que toute l'équipe utilise les mêmes versions

```bash
git add .terraform.lock.hcl  # ✅ commiter
git add .terraform/           # ❌ ne pas commiter
git add terraform.tfvars      # ❌ souvent des secrets
```

---

# Démonstration — Premier `terraform init`

```bash
mkdir demo && cd demo

cat > providers.tf << 'EOF'
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
EOF

terraform init
```

---

# Notre première ressource

```hcl
resource "random_pet" "nom_serveur" {
  length    = 2
  separator = "-"
}

output "nom" {
  value = random_pet.nom_serveur.id
}
```

```bash
terraform plan
terraform apply
terraform show
```

---

# Resource Addresses

Pour référencer une ressource dans Terraform :

```
<type>.<nom_local>.<attribut>
```

```hcl
resource "aws_instance" "web" { ... }

# Référence depuis une autre ressource :
resource "aws_eip" "ip" {
  instance = aws_instance.web.id  # ← référence
}
```

Terraform détecte automatiquement les dépendances.

---

<!-- _class: title -->

# TD 0 — Installation & Premier apply

**Durée : 20 min**

**Ce que vous allez faire :**

- Installer Terraform
- Vérifier l'installation
- Écrire votre première ressource et faire un `apply`

```bash
# Workflow Git
git checkout -b td0-VOTRE_PRENOM
git add td/td0/ && git commit -m "td0: done"
git push origin td0-VOTRE_PRENOM
# → ouvrir une PR sur GitHub
```

---

<!-- _class: title -->

# Partie 2

## State, Variables & Outputs

---

# Le State Terraform

Terraform maintient un fichier `terraform.tfstate`.

- Mappe les ressources HCL ↔ ressources réelles
- Contient les IDs, IPs, attributs de chaque ressource
- **Ne jamais éditer à la main**
- **Ne pas commiter** (peut contenir des secrets)

```bash
terraform show          # Affiche le state lisiblement
terraform state list    # Liste les ressources dans le state
terraform state show aws_instance.web  # Détail d'une ressource
```

---

# State distant (Remote Backend)

En équipe, le state doit être **centralisé et verrouillé**.

```hcl
terraform {
  backend "s3" {
    bucket = "mon-terraform-state"
    key    = "prod/terraform.tfstate"
    region = "us-east-1"
  }
}
```

- S3 stocke le state
- Le verrouillage est natif dans S3 depuis AWS provider 5.x (`use_lockfile = true`)
- Vous verrez encore DynamoDB dans les tutos — c'est l'ancienne méthode, aujourd'hui dépréciée

---

# Variables — Déclaration

```hcl
# variables.tf
variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
  default     = "t2.micro"
}

variable "environment" {
  description = "Environnement (dev, staging, prod)"
  type        = string
  # pas de default = obligatoire
}
```

---

# Variables — Utilisation

```hcl
resource "aws_instance" "web" {
  instance_type = var.instance_type
  ami           = "ami-0c02fb55956c7d316"

  tags = {
    Environment = var.environment
  }
}
```

---

# Variables — Comment les passer ?

```bash
# 1. Fichier tfvars
echo 'environment = "dev"' > terraform.tfvars

# 2. Flag -var
terraform apply -var="environment=dev"

# 3. Variable d'environnement
export TF_VAR_environment=dev

# 4. Interactif (Terraform demande)
terraform apply
```

Ordre de priorité : env vars < tfvars < -var < interactif

---

# Types de variables

| Type          | Description                                       |
| ------------- | ------------------------------------------------- |
| `string`      | Texte Unicode — `"hello"`                         |
| `number`      | Entier ou décimal — `15`, `6.28`                  |
| `bool`        | Booléen — `true` / `false`                        |
| `list(type)`  | Séquence ordonnée — `["a", "b"]`                  |
| `set(type)`   | Collection de valeurs uniques, non ordonnée       |
| `map(type)`   | Paires clé/valeur — `{ key = "val" }`             |
| `object({…})` | Structure avec attributs nommés et typés          |
| `tuple([…])`  | Séquence de types hétérogènes                     |
| `null`        | Absence de valeur — équivaut à omettre l'argument |

```hcl
variable "port"        { type = number;      default = 8080 }
variable "enabled"     { type = bool;        default = true }
variable "name"        { type = string }
variable "az_list"     { type = list(string); default = ["us-east-1a", "us-east-1b"] }
variable "unique_tags" { type = set(string) }
variable "tags"        { type = map(string);  default = { Project = "demo" } }
variable "server" {
  type = object({ name = string, port = number })
}
```

---

# Types de variables — exemples (1/2)

```hcl
variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "instance_count" {
  type    = number
  default = 2
}

variable "enable_monitoring" {
  type    = bool
  default = false
}

variable "availability_zones" {
  type    = list(string)
  default = ["eu-west-1a", "eu-west-1b"]
}
```

---

# Types de variables — exemples (2/2)

```hcl
variable "allowed_cidrs" {
  type    = set(string)
  default = ["10.0.0.0/8", "192.168.0.0/16"]
}

variable "tags" {
  type    = map(string)
  default = { Project = "demo", Owner = "formation" }
}

variable "server_config" {
  type = object({
    name         = string
    port         = number
    enable_https = bool
  })
  default = { name = "web", port = 80, enable_https = false }
}
```

---

# Outputs

Exposer des valeurs après un `apply`.

```hcl
# outputs.tf
output "instance_ip" {
  description = "IP publique de l'instance"
  value       = aws_instance.web.public_ip
}

output "instance_id" {
  value = aws_instance.web.id
}
```

```bash
terraform output             # Affiche tous les outputs
terraform output instance_ip # Un seul
```

---

# Locals

Des valeurs calculées, locales au module.

```hcl
locals {
  name_prefix = "${var.environment}-${var.project}"
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_instance" "web" {
  tags = local.common_tags
}
```

---

# Data Sources

Lire des données existantes sans les gérer.

```hcl
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "web" {
  ami = data.aws_ami.amazon_linux.id
}
```

---

<!-- _class: title -->

# TD 1 — Variables, State & Outputs

**Durée : 45 min**

**Ce que vous allez faire :**

- Déclarer des variables (`string`, `number`)
- Créer des ressources avec `count`
- Écrire des outputs dont un `sensitive`
- Explorer le state avec `terraform state list`
- Surcharger les variables avec `.tfvars`

---

<!-- _class: title -->

# TD 1 — Workflow Git

```bash
git checkout -b td1-VOTRE_PRENOM

# codez dans td/td1/

git add td/td1/
git commit -m "td1: done"
git push origin td1-VOTRE_PRENOM
```

→ ouvrir une **Pull Request** sur GitHub

---

<!-- _class: title -->

# Partie 3

## Modules

---

# Pourquoi les modules ?

Sans modules : copier-coller entre projets, incohérences.

Avec modules : **réutilisabilité**, **encapsulation**, **standardisation**.

```
modules/
└── ec2-instance/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf

envs/
├── dev/
│   └── main.tf   ← appelle le module
└── prod/
    └── main.tf   ← même module, paramètres différents
```

---

# Appeler un module

```hcl
module "web_server" {
  source = "./modules/ec2-instance"

  instance_type = "t2.micro"
  environment   = "dev"
  name          = "web"
}

output "web_ip" {
  value = module.web_server.public_ip
}
```

---

# Structure d'un module

```hcl
# modules/ec2-instance/variables.tf
variable "instance_type" {
  type    = string
  default = "t2.micro"
}
variable "name" { type = string }
variable "environment" { type = string }
```

```hcl
# modules/ec2-instance/outputs.tf
output "public_ip" {
  value = aws_instance.this.public_ip
}
output "instance_id" {
  value = aws_instance.this.id
}
```

---

# Sources de modules

```hcl
# Local
module "vpc" {
  source = "./modules/vpc"
}

# Registry Terraform (Hashicorp)
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"
}

# Git
module "vpc" {
  source = "git::https://github.com/org/repo.git//modules/vpc"
}
```

---

# Expressions utiles — count

```hcl
resource "aws_instance" "web" {
  count         = 3
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  tags = {
    Name = "web-${count.index}"
  }
}

# Référence : aws_instance.web[0], aws_instance.web[1]...
output "ips" {
  value = aws_instance.web[*].public_ip
}
```

---

# Expressions utiles — for_each

```hcl
variable "buckets" {
  default = ["logs", "assets", "backups"]
}

resource "aws_s3_bucket" "this" {
  for_each = toset(var.buckets)
  bucket   = "mon-projet-${each.key}"
}

# Référence : aws_s3_bucket.this["logs"]
```

Préférer `for_each` à `count` quand les ressources sont nommées.

---

<!-- _class: title -->

# TD 2 — Modules & Réutilisabilité

**Durée : 45 min**

**Ce que vous allez faire :**

- Créer un module Terraform réutilisable (`variables`, `main`, `outputs`)
- L'appeler plusieurs fois avec `for_each`
- Utiliser les outputs d'un module dans la racine
- Modifier le module et observer l'impact sur le plan

```bash
# Workflow Git
git checkout -b td2-VOTRE_PRENOM
git add td/td2/ && git commit -m "td2: done"
git push origin td2-VOTRE_PRENOM
# → ouvrir une PR sur GitHub
```

---

<!-- _class: title -->

# Partie 4

## Déploiement AWS

---

# Notre infrastructure cible

```
Internet
    │
    ▼
┌─────────────┐
│     VPC     │
│  10.0.0.0/16│
│  ┌────────┐ │
│  │Subnet  │ │
│  │public  │ │
│  │        │ │
│  │  EC2   │ │
│  │ (web)  │ │
│  └────────┘ │
└─────────────┘
    State → S3
```

---

# Étape 1 — Backend S3

```hcl
terraform {
  backend "s3" {
    bucket = "tf-state-VOTRE-NOM"
    key    = "td3/terraform.tfstate"
    region = "us-east-1"
  }
}
```

```bash
# Créer le bucket d'abord
aws s3 mb s3://tf-state-VOTRE-NOM --region us-east-1
terraform init
```

---

# Étape 2 — VPC & Subnet

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "tf-formation" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = { Name = "tf-public" }
}
```

---

# Étape 3 — Internet Gateway

```hcl
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "tf-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
```

---

# Étape 4 — Security Group & EC2

```hcl
resource "aws_security_group" "web" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

---

# Étape 4 — EC2 (suite)

```hcl
resource "aws_instance" "web" {
  ami                    = "ami-0c02fb55956c7d316"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    echo "<h1>Terraform !</h1>" > /var/www/html/index.html
  EOF

  tags = { Name = "tf-web" }
}
```

---

# Workspaces

Gérer plusieurs environnements avec le même code.

```bash
terraform workspace new dev
terraform workspace new prod
terraform workspace list
terraform workspace select dev
```

```hcl
locals {
  instance_type = terraform.workspace == "prod" ? "t2.small" : "t2.micro"
}
```

---

# Bonnes pratiques

- **State distant** dès le premier jour en équipe
- **Ne jamais commiter** `.tfstate` ni `.tfvars` avec des secrets
- **Toujours** lire le `plan` avant d'`apply`
- **`terraform fmt`** pour formatter le code
- **`terraform validate`** avant de commiter
- Séparer les environnements (dossiers ou workspaces)
- Tagger toutes les ressources

---

<!-- _class: title -->

# TD 3 — Déploiement AWS complet

**Durée : 1h30**

**Ce que vous allez déployer :**

- VPC + Subnet public + Internet Gateway + Route Table
- Security Group (port 80 ouvert)
- Instance EC2 avec Apache → `http://<IP>/`
- State stocké dans S3

```bash
# Workflow Git
git checkout -b td3-VOTRE_PRENOM
# ⚠ ne committez PAS .terraform/ ni terraform.tfstate
git add td/td3/ && git commit -m "td3: done"
git push origin td3-VOTRE_PRENOM
# → ouvrir une PR sur GitHub
```

---

<!-- _class: title -->

# Récap du jour

---

# Ce qu'on a vu

| Concept                | Commandes clés                 |
| ---------------------- | ------------------------------ |
| Providers & Init       | `terraform init`               |
| Plan / Apply / Destroy | `terraform plan/apply/destroy` |
| State                  | `terraform show`, `state list` |
| Variables & Outputs    | `var.*`, `output`              |
| Modules                | `module {}`, `source`          |
| AWS                    | VPC, Subnet, IGW, SG, EC2      |
| Backend distant        | S3 backend                     |

---

# Quand un upgrade casse tout

Provider AWS `3.x → 4.x` — breaking changes sur S3 :

```hcl
# AWS provider 3.x
resource "aws_s3_bucket" "logs" {
  bucket = "mon-bucket"
  acl    = "private"       # ← supprimé en v4
  versioning {
    enabled = true         # ← supprimé en v4
  }
}
```

```hcl
# AWS provider 4.x+ — ressources séparées
resource "aws_s3_bucket" "logs"            { bucket = "mon-bucket" }
resource "aws_s3_bucket_acl" "logs"        { bucket = aws_s3_bucket.logs.id; acl = "private" }
resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration { status = "Enabled" }
}
```

→ Le `.terraform.lock.hcl` protège contre un `init -upgrade` accidentel.

---

# Slides bonus

_À utiliser si on a du temps — dans l'ordre ou pas._

---

# terraform import

Récupérer dans le state une ressource créée à la main (hors Terraform).

```bash
# Cas réel : un collègue a créé un bucket S3 à la main dans la console
aws s3 mb s3://bucket-cree-a-la-main

# On écrit le bloc resource dans main.tf
# resource "aws_s3_bucket" "legacy" { bucket = "bucket-cree-a-la-main" }

# On importe
terraform import aws_s3_bucket.legacy bucket-cree-a-la-main

# Maintenant terraform plan doit afficher "No changes"
terraform plan
```

→ Utile pour "terraformer" une infra existante sans la recréer.

---

# terraform taint / replace

Forcer la recréation d'une ressource au prochain apply.

```bash
# Ancienne syntaxe (< 0.15)
terraform taint aws_instance.web

# Syntaxe actuelle
terraform apply -replace="aws_instance.web"
```

Cas d'usage : une instance EC2 dont le `user_data` n'a pas été rejoué, une ressource dans un état incohérent.

> ⚠️ Provoque une **destruction puis recréation** — nouvelle IP, interruption de service.

---

# terraform console

Un REPL pour tester des expressions HCL sans apply.

```bash
terraform console
```

```hcl
> var.environment
"dev"

> "prefix-${var.environment}"
"prefix-dev"

> cidrsubnet("10.0.0.0/16", 8, 1)
"10.0.1.0/24"

> [for i in range(3) : "server-${i}"]
["server-0", "server-1", "server-2"]
```

Idéal pour débugger des expressions `for`, des fonctions, des interpolations.

---

# Fonctions utiles

```hcl
# Chaînes
lower("DEV")                        # "dev"
format("server-%02d", 3)            # "server-03"
trimspace("  hello  ")              # "hello"

# Listes / Maps
length(["a", "b", "c"])             # 3
flatten([["a", "b"], ["c"]])        # ["a", "b", "c"]
merge({a = 1}, {b = 2})             # {a=1, b=2}
keys({a = 1, b = 2})                # ["a", "b"]

# Réseau
cidrsubnet("10.0.0.0/16", 8, 2)     # "10.0.2.0/24"
cidrhost("10.0.1.0/24", 5)          # "10.0.1.5"

# Fichiers
file("./scripts/init.sh")           # contenu du fichier
templatefile("./tpl.tftpl", {name = "web"})
```

---

# Un vrai incident de prod

**Contexte :** pipeline CI/CD, `terraform apply` automatique sur merge main.

```
dev fait : terraform apply -var="instance_count=0"
           → détruit toutes les EC2 de prod
           → site down pendant 8 min
```

**Ce qui aurait évité ça →**

---

# Un vrai incident de prod — les garde-fous

```hcl
# 1. Lifecycle protect
resource "aws_instance" "web" {
  lifecycle {
    prevent_destroy = true
  }
}

# 2. Variable avec validation
variable "instance_count" {
  validation {
    condition     = var.instance_count >= 1
    error_message = "Au moins 1 instance requise."
  }
}
```

→ Terraform a des garde-fous — encore faut-il les activer.

---

# Pour aller plus loin

- **Terraform Registry** — modules communautaires
- **HCP Terraform** — remote state + runs managés (ex Terraform Cloud)
- **Terragrunt** — wrapper pour DRY configs
- **Checkov / tfsec** — sécurité as code

---

# L'écosystème autour de Terraform

| Outil          | Rôle                                                                 |
| -------------- | -------------------------------------------------------------------- |
| **tfenv**      | Gérer plusieurs versions de Terraform sur une même machine           |
| **tflint**     | Linter — repère erreurs et mauvaises pratiques avant le `plan`       |
| **checkov**    | Scanner de sécurité — détecte les misconfigurations dans le code IaC |
| **terragrunt** | Wrapper au-dessus de Terraform — DRY entre environnements/modules    |

```bash
# tfenv — changer de version Terraform par projet (.terraform-version)
tfenv install 1.13.4 && tfenv use 1.13.4

# tflint — attrape les fautes avant même terraform plan
tflint --init && tflint

# checkov — scan de sécurité statique sur tout le repo
checkov -d .

# terragrunt — un seul apply pour plusieurs modules/environnements
terragrunt run-all apply
```

→ Utile dès qu'un projet grossit : plusieurs devs, plusieurs environnements, exigences de sécurité.

---

<!-- _class: title -->

# Questions ?

---

<!-- _class: title -->

# Feedback

Un avis, une remarque, une suggestion pour la prochaine session ?

![QR Code feedback w:250](https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=https://docs.google.com/forms/d/e/1FAIpQLSdfU-57TBJsBaOw6J6phyHFjgCCk1BJYs6o5Cjzc3hc8Sbq0A/viewform)

Merci d'avoir suivi la formation !
