# TD 1 — Variables, State & Outputs

**Durée estimée :** 45 min  
**Objectif :** Créer une configuration Terraform avec variables, outputs et explorer le state.

---

## Contexte

Tu vas créer une configuration qui génère un nom de serveur aléatoire et un mot de passe sécurisé, avec des variables pour personnaliser le résultat.

---

## Étape 1 — Initialisation

```bash
mkdir td1 && cd td1
```

Crée `providers.tf` :

```hcl
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
```

```bash
terraform init
```

---

## Étape 2 — Variables

Crée `variables.tf` avec 3 variables :

| Nom | Type | Default | Description |
|-----|------|---------|-------------|
| `environment` | `string` | `"dev"` | Nom de l'environnement |
| `server_count` | `number` | `2` | Nombre de serveurs à nommer |
| `password_length` | `number` | `16` | Longueur du mot de passe |

```hcl
# variables.tf

variable "environment" {
  # à compléter
}

variable "server_count" {
  # à compléter
}

variable "password_length" {
  # à compléter
}
```

---

## Étape 3 — Ressources

Crée `main.tf` avec :
- Une ressource `random_pet` nommée `server_name` (`count = var.server_count`, `prefix = var.environment`, `length = 2`)
- Une ressource `random_password` nommée `db_password` (`length = var.password_length`, `special = true`)
- Un `locals` qui construit `server_names` : liste des `.id` de chaque `random_pet` (utilise une expression `for`)

```hcl
# main.tf

resource "random_pet" "server_name" {
  # à compléter
}

resource "random_password" "db_password" {
  # à compléter
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

locals {
  server_names = # à compléter
}
```

---

## Étape 4 — Outputs

Crée `outputs.tf` avec 3 outputs :
- `server_names` → `local.server_names`
- `db_password` → le résultat du password (**sensitive !**)
- `environment` → la variable d'environnement

```hcl
# outputs.tf

output "server_names" {
  # à compléter
}

output "db_password" {
  # à compléter — ne pas oublier sensitive = true
}

output "environment" {
  # à compléter
}
```

---

## Étape 5 — Apply et exploration

```bash
terraform plan
terraform apply

# Explorer le state
terraform state list
terraform state show random_pet.server_name[0]

# Voir les outputs
terraform output
terraform output server_names
terraform output db_password
```

---

## Étape 6 — Modifier les variables

Crée `terraform.tfvars` :

```hcl
# terraform.tfvars — à compléter
# environment    = ?
# server_count   = ?
# password_length = ?
```

Valeurs à utiliser : env `"prod"`, 4 serveurs, mot de passe de 24 caractères.

```bash
terraform plan   # Que va-t-il se passer ?
terraform apply
```

> **Question :** Combien de ressources sont créées ? Détruites ? Modifiées ?

---

## Étape 7 — Nettoyage

```bash
terraform destroy
```

---

## Bonus — Pour aller plus loin

1. Ajoute une variable `project_name` de type `string` sans valeur par défaut. Que se passe-t-il lors du `plan` ?

2. Passe-la via la ligne de commande :
   ```bash
   terraform apply -var="project_name=formation"
   ```

3. Crée une variable de type `map(string)` pour des tags communs et utilise-la dans un `local`.
