# TD 0 — Installation & Premier apply

**Durée estimée :** 20 min  
**Objectif :** Installer Terraform, vérifier l'environnement et faire tourner une première ressource.

---

## Étape 1 — Installer Terraform

### macOS (Homebrew)

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

### Linux (Ubuntu/Debian)

````bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform```

### Windows (Chocolatey)

```powershell
choco install terraform
````

---

## Étape 2 — Vérifier l'installation

```bash
terraform version
```

Tu dois voir quelque chose comme :

```
Terraform v1.x.x
on darwin_arm64
```

---

## Étape 3 — Premier projet

```bash
mkdir td0 && cd td0
```

Crée `main.tf` avec une ressource `random_pet` qui génère un nom aléatoire :

```hcl
# main.tf

terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

resource "random_pet" "mon_nom" {
  # à compléter : génère un nom de 2 mots
}
```

---

## Étape 4 — Les 4 commandes

```bash
# 1. Télécharger le provider
terraform init

# 2. Voir ce qui va être créé
terraform plan

# 3. Créer la ressource
terraform apply

# 4. Voir le résultat
terraform output   # (rien pour l'instant)
terraform state list
terraform state show random_pet.mon_nom
```

---

## Étape 5 — Ajouter un output

Ajoute dans `main.tf` un bloc `output` qui affiche l'id du random_pet.

```hcl
output "nom_genere" {
  value = # à compléter
}
```

```bash
terraform apply
terraform output nom_genere
```

---

## Étape 6 — Modifier et observer

Change la valeur de `length` dans `random_pet` (ex: passe à 3 mots).

```bash
terraform plan   # Que va-t-il se passer ? Création ou modification ?
terraform apply
```

> **Observation :** `random_pet` est une ressource immuable — Terraform la **recrée** à chaque changement.

---

## Étape 7 — Nettoyage

```bash
terraform destroy
```

---

## Bonus

1. Ajoute un second `random_pet` avec un `prefix = "serveur"` et affiche les deux noms via des outputs.
2. Explore le fichier `terraform.tfstate` généré : qu'est-ce qu'il contient ?
