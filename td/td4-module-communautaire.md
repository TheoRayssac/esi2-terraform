# TD 4 — Lire et utiliser un module communautaire

**Durée estimée :** 45 min
**Objectif :** Apprendre à lire la documentation _et_ le code source d'un module Terraform publié par la communauté (registry), pour être capable de t'en servir sans qu'on te mâche le travail.

> **Prérequis :** Variables AWS exportées (voir TD 3).

---

## Contexte

Jusqu'ici tu as écrit toutes tes ressources à la main. En vrai, sur un projet réel, on réutilise très souvent des **modules communautaires** déjà écrits, testés et maintenus par d'autres — plutôt que de réinventer un VPC ou une instance EC2 à chaque fois.

Le module qu'on va étudier : [`terraform-aws-modules/ec2-instance/aws`](https://registry.terraform.io/modules/terraform-aws-modules/ec2-instance/aws/latest), maintenu par la communauté `terraform-aws-modules` — un des ensembles de modules AWS les plus utilisés au monde.

Le but est que tu ailles chercher les réponses toi-même dans la doc et le code source. Prends le temps de vraiment lire, pas juste scanner.

---

## Étape 1 — La page Registry

Ouvre : https://registry.terraform.io/modules/terraform-aws-modules/ec2-instance/aws/latest

Réponds (sur un bout de papier, un fichier, peu importe) :

1. Quelle est la dernière version publiée du module ?
2. Combien de "downloads" a ce module ? Qu'est-ce que ça te dit sur sa fiabilité ?
3. Quel bloc faut-il écrire pour l'appeler dans ton propre `main.tf` ? (Regarde le bouton "Copy Snippet")

---

## Étape 2 — L'onglet "Inputs"

Toujours sur le Registry, clique sur l'onglet **Inputs**.

1. Combien de variables sont **obligatoires** (pas de colonne "Default") ? Liste-les.
2. Cherche la variable `ami`. Quel est son type ? Que se passe-t-il si tu ne la renseignes pas ?
3. Cherche la variable `create`. À ton avis, à quoi sert-elle ? (Indice : presque tous les modules `terraform-aws-modules` ont cette variable — c'est une convention.)
4. Trouve une variable qui gère les **tags**. Y en a-t-il plusieurs (ex: tags de l'instance vs tags des volumes) ?

---

## Étape 3 — L'onglet "Outputs"

1. Quel output te donne l'IP publique de l'instance créée ?
2. Quel output te donne l'ID de l'instance ?
3. Si tu appelles ce module avec `for_each`, comment est-ce que ces outputs changent de forme ? (Réfléchis à ce que tu as vu au TD 2.)

---

## Étape 4 — Le code source

Sur la page Registry, clique sur **"Source Code"** (ça t'amène sur GitHub).

Ouvre le fichier `main.tf` du module et réponds :

1. Combien de ressources `resource` différentes (types) sont créées à l'intérieur de ce module ? (Il y en a plus qu'une seule instance EC2.)
2. Le module utilise-t-il `count` ou `for_each` en interne pour gérer la variable `create` ? Regarde comment `create` est utilisée dans les blocs `resource` (souvent via un `count = var.create ? 1 : 0`). Pourquoi ce pattern plutôt qu'un simple `if` ?
3. Ouvre `variables.tf` du repo : les défauts que tu vois sont-ils les mêmes que ceux affichés sur le Registry ?
4. Ouvre `versions.tf` (ou équivalent) : quelle version du provider AWS et quelle version de Terraform sont requises ?

> **Pourquoi cette étape compte :** la page Registry résume la doc, mais seul le code source dit la vérité sur le comportement exact. Sur un vrai projet, tu devras souvent aller lire le code d'un module pour comprendre un comportement inattendu.

---

## Étape 5 — Utiliser le module

Maintenant que tu l'as lu, utilise-le. Crée un projet `td4/` avec un `providers.tf`, un `variables.tf`, un `main.tf` et un `outputs.tf`.

Dans `main.tf` :

```hcl
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.0"

  name = "td4-instance"

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = []

  tags = {
    Project = "tf-formation-td4"
  }
}
```

Dans `outputs.tf`, expose `module.ec2_instance.public_ip` et `module.ec2_instance.id` — **sans regarder la doc**, retrouve les bons noms d'attributs à partir de ce que tu as lu à l'Étape 3.

```bash
terraform init
terraform plan    # combien de ressources vont être créées ? Compare avec ta réponse à l'Étape 4.1
terraform apply
```

---

## Étape 6 — Nettoyage

```bash
terraform destroy
```

---

## Bonus — Questions de réflexion

1. **Pourquoi toujours pin une version (`version = "~> 5.0"`) sur un module externe ?** Que risque-t-il de se passer si tu ne le fais pas et que les mainteneurs publient une v6 avec des breaking changes ?
2. **Avantages / inconvénients** d'utiliser ce module plutôt que d'écrire toi-même la ressource `aws_instance` (comme au TD 3) ?
3. Le module crée potentiellement une **clé SSH**, un **volume EBS additionnel**, une **entrée dans un placement group**... Comment as-tu découvert ça — en lisant le Registry ou en lisant le code source ? Qu'est-ce que ça te dit sur où chercher en priorité la prochaine fois ?
4. Si tu devais auditer ce module avant de l'utiliser en production (sécurité, maintenance), quels 3 éléments regarderais-tu en premier sur son repo GitHub ?
