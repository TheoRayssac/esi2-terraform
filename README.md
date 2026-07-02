# Formation Terraform — 1 jour

## Pour les étudiants

### 1. Forker ce repo

Clique sur **Fork** en haut à droite de la page GitHub, puis clone ton fork :

```bash
git clone https://github.com/TON_COMPTE/terraform-formation.git
cd terraform-formation
```

### 2. Workflow par TD

Pour chaque TD, crée une branche avec ton prénom :

```bash
# TD 1
git checkout -b td1-TONPRENOM

# Travaille dans td/td1/
# ...

git add td/td1/
git commit -m "td1: done"
git push origin td1-TONPRENOM
```

Puis ouvre une **Pull Request** vers le repo d'origine.

> Ne committez pas `.terraform/`, `terraform.tfstate` ni vos clés AWS — le `.gitignore` les exclut déjà.

### 3. TDs disponibles

| TD | Sujet | Durée |
|----|-------|-------|
| [TD 1](td/td1-variables-state.md) | Variables, State & Outputs | 45 min |
| [TD 2](td/td2-modules.md) | Modules & Réutilisabilité | 45 min |
| [TD 3](td/td3-aws.md) | Déploiement AWS complet | 1h30 |

### 4. Slides

Le PDF du cours est disponible : [slides.pdf](slides.pdf)

---

## Pour le formateur

### Générer le PDF

```bash
make install   # une seule fois
make pdf
```

### Solutions

Les corrigés sont dans `solutions/` (non versionné, `.gitignore`).
