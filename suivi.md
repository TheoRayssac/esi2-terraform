# Formation Terraform — Fil rouge étudiant

> Garde ce fichier ouvert pendant toute la formation. Il résume les concepts clés et les commandes importantes.

---

## Setup initial

```bash
# Vérifier que Terraform est installé
terraform version

# Configurer AWS (avec les clés fournies)
export AWS_ACCESS_KEY_ID="<AWS_ACCESS_KEY_ID>"
export AWS_SECRET_ACCESS_KEY="<AWS_SECRET_ACCESS_KEY>"
export AWS_DEFAULT_REGION="us-east-1"

# Vérifier l'accès AWS
aws sts get-caller-identity
```

---

## Partie 1 — Fondamentaux

### Les 4 commandes essentielles

```bash
terraform init      # À faire UNE FOIS par projet (ou après ajout de provider)
terraform plan      # Toujours avant apply — lire le diff !
terraform apply     # Applique. Taper "yes" pour confirmer
terraform destroy   # Détruit tout. Irréversible.
```

### Structure d'un bloc HCL

```hcl
resource "type_ressource" "nom_local" {
  argument = valeur
}
```

- `type_ressource` : défini par le provider (ex: `aws_instance`)
- `nom_local` : nom que TU choisis, utilisé dans le code HCL uniquement
- Pour référencer : `type_ressource.nom_local.attribut`

### Provider minimal

```hcl
# providers.tf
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

### Fichiers à mettre dans .gitignore

```
.terraform/
terraform.tfstate
terraform.tfstate.backup
*.tfvars        # si contient des secrets
.terraform.lock.hcl  # optionnel, mais souvent commité
```

---

tfstate

```
{
  "version": 4,              // Version du format du fichier state (pas de Terraform)
  "terraform_version": "1.13.4", // Version de Terraform qui a écrit ce state
  "serial": 4,               // Compteur d'écritures — incrémenté à chaque apply/destroy
  "lineage": "fde64479-...", // UUID unique généré à l'init — identifie CE state (évite les mélanges)

  "outputs": {               // Les outputs déclarés dans outputs.tf
    "server_name": {
      "value": "vocal-lacewing", // Valeur calculée après l'apply
      "type": "string"           // Type Terraform
    }
  },

  "resources": [             // Liste de toutes les ressources gérées
    {
      "mode": "managed",     // "managed" = resource {} | "data" = data source {}
      "type": "random_pet",  // Le type de la ressource (provider_type)
      "name": "server_name", // Le nom local défini dans le HCL
      "provider": "provider[\"registry.terraform.io/hashicorp/random\"]", // Provider responsable

      "instances": [         // Une entrée par instance (count/for_each crée plusieurs instances)
        {
          "schema_version": 0,   // Version du schéma interne du provider pour ce type
          "attributes": {        // Tous les attributs réels de la ressource après création
            "id": "vocal-lacewing", // L'ID de la ressource — sert à la référencer (random_pet.server_name.id)
            "keepers": null,        // Argument non utilisé (forcerait la recréation si changé)
            "length": 2,            // Valeur de l'argument length qu'on avait passé
            "prefix": null,         // Non utilisé
            "separator": "-"        // Valeur de l'argument separator
          },
          "sensitive_attributes": [], // Liste des attributs marqués sensitive (masqués dans les outputs)
          "identity_schema_version": 0
        }
      ]
    }
  ],

  "check_results": null  // Résultats des blocs check {} (assertions Terraform) — aucun ici
}
```

## Partie 2 — State, Variables, Outputs

### State

- `terraform.tfstate` = mémoire de Terraform (ce qui existe réellement)
- Ne jamais éditer à la main
- En équipe : toujours utiliser un backend distant

```bash
terraform show              # Affiche le state en clair
terraform state list        # Liste les ressources
terraform state show <res>  # Détail d'une ressource
terraform state rm <res>    # Retirer du state (sans détruire)
```

### Variables

```hcl
# variables.tf — déclaration
variable "nom_variable" {
  description = "..."
  type        = string        # string, number, bool, list, map, object
  default     = "valeur"      # optionnel
}

# utilisation
resource "..." "..." {
  argument = var.nom_variable
}
```

Façons de passer une valeur :

1. `terraform.tfvars` : `nom_variable = "valeur"`
2. Flag : `terraform apply -var="nom_variable=valeur"`
3. Env : `export TF_VAR_nom_variable=valeur`

### Outputs

```hcl
# outputs.tf
output "nom_output" {
  description = "..."
  value       = ressource.nom.attribut
}
```

```bash
terraform output            # Tous les outputs
terraform output nom_output # Un seul
```

### Locals

```hcl
locals {
  prefix = "${var.env}-${var.project}"
}

# Utilisation
resource "..." "..." {
  name = local.prefix
}
```

### Backend S3

```hcl
terraform {
  backend "s3" {
    bucket = "nom-du-bucket-state"
    key    = "chemin/terraform.tfstate"
    region = "us-east-1"
  }
}
```

> Après avoir ajouté/modifié le backend : `terraform init -reconfigure`

> Le verrouillage du state est natif dans S3 depuis AWS provider 5.x (`use_lockfile = true`). L'ancienne méthode avec DynamoDB est dépréciée — vous la verrez encore dans beaucoup de tutos.

---

## Partie 3 — Modules

### Appeler un module

```hcl
module "nom_module" {
  source = "./modules/mon-module"   # chemin local
  # ou source = "terraform-aws-modules/vpc/aws"  # registry

  variable1 = "valeur"
  variable2 = var.ma_variable
}

# Accéder aux outputs du module
output "..." {
  value = module.nom_module.nom_output
}
```

### Structure d'un module

```
modules/mon-module/
├── main.tf        # les ressources
├── variables.tf   # les inputs du module
└── outputs.tf     # les outputs exposés
```

### count vs for_each

```hcl
# count — pour N ressources identiques
resource "aws_instance" "web" {
  count = 3
  tags  = { Name = "web-${count.index}" }
}
# Référence : aws_instance.web[0]

# for_each — pour des ressources nommées
resource "aws_s3_bucket" "this" {
  for_each = toset(["logs", "assets"])
  bucket   = "mon-projet-${each.key}"
}
# Référence : aws_s3_bucket.this["logs"]
```

---

## Partie 4 — AWS

### Data sources utiles

```hcl
# Récupérer l'AMI Amazon Linux la plus récente
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Récupérer les AZ disponibles
data "aws_availability_zones" "available" {
  state = "available"
}
```

### Cheatsheet ressources AWS

| Ressource               | Type Terraform                |
| ----------------------- | ----------------------------- |
| VPC                     | `aws_vpc`                     |
| Subnet                  | `aws_subnet`                  |
| Internet Gateway        | `aws_internet_gateway`        |
| Route Table             | `aws_route_table`             |
| Association Route Table | `aws_route_table_association` |
| Security Group          | `aws_security_group`          |
| Instance EC2            | `aws_instance`                |
| Bucket S3               | `aws_s3_bucket`               |
| RDS                     | `aws_db_instance`             |

### Commandes utiles au quotidien

```bash
terraform fmt           # Formater le code
terraform validate      # Valider la syntaxe
terraform plan -out=plan.tfplan   # Sauvegarder un plan
terraform apply plan.tfplan       # Appliquer le plan sauvegardé
terraform graph | dot -Tsvg > graph.svg  # Visualiser les dépendances
```

---

## Erreurs fréquentes

| Erreur                                         | Cause probable                          |
| ---------------------------------------------- | --------------------------------------- |
| `Error: No valid credential sources found`     | Variables AWS non exportées             |
| `Error acquiring the state lock`               | Un autre apply est en cours (ou planté) |
| `Error: Provider produced inconsistent result` | Bug provider ou version incompatible    |
| `Error: Reference to undeclared resource`      | Faute de frappe dans la référence       |
| `Error: Backend initialization required`       | Lancer `terraform init`                 |

---

## Ressources

- Documentation officielle : https://developer.hashicorp.com/terraform/docs
- Registry Terraform : https://registry.terraform.io
- Provider AWS : https://registry.terraform.io/providers/hashicorp/aws/latest/docs
