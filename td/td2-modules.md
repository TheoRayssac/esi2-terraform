# TD 2 — Modules

**Durée estimée :** 45 min  
**Objectif :** Extraire une configuration en module réutilisable et l'appeler plusieurs fois.

---

## Contexte

Tu vas créer un module qui génère une "application" (un nom + des métadonnées), puis l'appeler pour plusieurs applications depuis une configuration racine.

---

## Structure cible

```
td2/
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
└── modules/
    └── app/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## Étape 1 — Créer le module

```bash
mkdir -p td2/modules/app && cd td2
```

### `modules/app/variables.tf`

3 variables à déclarer :

| Nom | Type | Default | Description |
|-----|------|---------|-------------|
| `app_name` | `string` | — | Nom de l'application |
| `environment` | `string` | — | Environnement |
| `version_label` | `string` | `"1.0.0"` | Version |

```hcl
# modules/app/variables.tf
# à compléter
```

### `modules/app/main.tf`

Crée :
- `random_id.app_id` avec `byte_length = 4`
- `random_password.app_secret` avec `length = 32, special = false`
- Un `local` `full_name` qui concatène `environment`, `app_name` et `random_id.app_id.hex`

```hcl
# modules/app/main.tf
# à compléter
```

### `modules/app/outputs.tf`

3 outputs :
- `full_name` → `local.full_name`
- `app_id` → le hex du random_id
- `app_secret` → le résultat du password (**sensitive !**)

```hcl
# modules/app/outputs.tf
# à compléter
```

---

## Étape 2 — Configuration racine

### `providers.tf`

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

### `variables.tf`

2 variables :
- `apps` : `list(string)`, default `["api", "frontend", "worker"]`
- `environment` : `string`, default `"dev"`

```hcl
# variables.tf
# à compléter
```

### `main.tf`

Appelle le module `./modules/app` avec `for_each = toset(var.apps)`.  
Passe `app_name = each.key` et `environment = var.environment`.

```hcl
# main.tf
module "applications" {
  # à compléter
}
```

### `outputs.tf`

2 outputs en utilisant une expression `for` sur `module.applications` :
- `app_names` → map `{ nom_app => full_name }`
- `app_ids` → map `{ nom_app => app_id }`

```hcl
# outputs.tf
# à compléter
```

---

## Étape 3 — Apply

```bash
terraform init
terraform plan
terraform apply
terraform output app_names
```

---

## Étape 4 — Modifier le module

Ajoute une variable `replicas` (type `number`, default `1`) au module.

Utilise-la pour créer plusieurs `random_id` avec `count = var.replicas` et exporte la liste dans un output `instance_ids`.

Mets à jour la configuration racine pour passer `replicas = 2` à l'app `api` uniquement.

```bash
terraform plan   # Que se passe-t-il pour "api" vs "frontend" ?
terraform apply
```

---

## Étape 5 — Nettoyage

```bash
terraform destroy
```

---

## Bonus — Questions de réflexion

1. **Pourquoi préfère-t-on `for_each` à `count` pour des modules ?**  
   Indice : que se passe-t-il si on retire `"frontend"` de la liste avec `count` vs `for_each` ?

2. **Que se passerait-il si deux développeurs faisaient un `apply` simultanément sans backend distant ?**

3. **Comment partager ce module avec une autre équipe sans copier le dossier ?**
