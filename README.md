# Mon labo Terraform

J'apprends mieux en pratiquant qu'en lisant la théorie. J'ai donc monté ce petit labo pour découvrir Terraform, avec Docker Desktop sous Windows.

## Ce qu'il fait

Un fichier, `main.tf`, et une commande suffisent pour lancer toute la chaîne :

nginx → nginx exporter → Prometheus → Grafana

- **nginx** sert une page web : http://localhost:8080
- **nginx exporter** transforme son état en métriques : http://localhost:9113/metrics
- **Prometheus** les collecte : http://localhost:9090
- **Grafana** est là pour les mettre en graphiques : http://localhost:3000

Les quatre conteneurs se parlent sur un réseau Docker que Terraform crée lui-même.

## Pour l'essayer

Démarre Docker Desktop, puis :

```powershell
terraform init
terraform apply
```

Sois patient avec Grafana : au premier démarrage, il prépare sa base de données pendant quelques minutes. La première connexion se fait avec `admin` / `admin`.

Pour vérifier que tout communique, tape `nginx_up` dans Prometheus. Si tu vois `1`, c'est gagné.

Pour tout supprimer : `terraform destroy` (les tableaux de bord Grafana partent avec).

## Une erreur qui m'a bloqué

Terraform ne trouvait pas Docker. La solution était d'indiquer la bonne adresse dans le fournisseur :

```hcl
host = "npipe:////./pipe/dockerDesktopLinuxEngine"
```

La commande `docker context ls` permet de voir celle qu'utilise ton PC.
