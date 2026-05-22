# Ops API - Eval

API REST de gestion de livres : Symfony + API Platform, avec conteneurisation.

## Structure du projet

>Quelques repères utiles pour naviguer rapidement dans le depot
>J'ai hésité à beaucoup modifier la structure ou garder plus ou moins la même.

- `ops-api/` : code de l'application Symfony / API Platform
- `docker/` : fichiers Docker utilisés pour construire et exposer les applications
- `docker/conf/` : configuration Caddy et PHP
- `script/` : scripts d'exploitation simples pour la sauvegarde et la restauration
- `docker-compose.yml` : orchestration locale de la stack `webserver + php + pgsql`

## Premier démarrage

### 1. Configurer l'environnement

Copier le fichier d'exemple et renseigner les variables :

```bash
cp .env.example .env
```

### 2. Démarrer la stack

```bash
docker compose up -d --build
```

ou

```bash
docker compose build
docker compose up -d
```

Attendre que tous les services soient `healthy` :

```bash
docker compose ps
```

### 3. Initialiser la base de données

> J'ai rajouté un entrypoint pour effectuer les migrations doctrines automatiquement au démarrage (car idempotent) mais ce n'est pas toujours conseillé, on a tendance à l'effectuer via un autre conteneur en prod par ex
> La DB est créée par le conteneur pgsql, et l'entrypoint génère les tables au premier démarrage, en appliquant les migrations

### 4. Charger les données initiales (optionnel)

```bash
docker exec ops-api php bin/console doctrine:fixtures:load --no-interaction
```

---

## Accès

> Caddy utilise HTTPS par défaut via notre config. Il faudrait bin évidemment avoir un nom de domaine pour configurer le TLS correctement. Je ne l'ai pas fais ici dans le cadre de l'évaluation.
> je me suis arrêté ici, mais on pourrait configurer un conteneur certbot, ou simplement remplacer `localhost` par `domaine.com`. Je ne connais pas bien caddy, mais Je crois qu'un de ses avantages c'est le https auto avec Let's Encrypt

## Restauration des données

### Sauvegarder la base manuellement

```bash
docker exec pgsql pg_dump -U $POSTGRES_USER $POSTGRES_DB > backups/db_$(date +%Y%m%d_%H%M%S).sql
```

### Sauvegarder la base automatiquement ( Prérequis : Installer et configurer Restic)

> Pour cette evaluation, je propose un script de sauvegarde base sur `pg_dump`, puis archive dans un depot `restic`, petit outil de sauvegarde open source.

Copier le fichier `script/backup.sh`dans `/usr/local/bin/backup.sh` de l'hôte

```
# ne pas oublier
chmod +x /usr/local/bin/backup.sh
```

Ensuite créer le cron

```cron
0 2 * * * /usr/local/bin/backup.sh >> /var/log/ops-api-backup.log 2>&1
```

### Restaurer depuis un dump

```bash
cat backups/<fichier>.sql | docker exec -i pgsql psql -U $POSTGRES_USER -d $POSTGRES_DB
```

### Restaurer depuis `restic`

Copier le fichier `script/restore.sh` dans `/usr/local/bin/restore.sh` de l'hote

```
# ne pas oublier
chmod +x /usr/local/bin/restore.sh
```

Pour restaurer le dernier snapshot disponible :

```bash
/usr/local/bin/restore.sh latest
```

Pour restaurer un snapshot precis :

```bash
restic snapshots
/usr/local/bin/restore.sh <snapshot_id>
```

### Vérifier après restauration

```bash
docker exec pgsql psql -U $POSTGRES_USER -d $POSTGRES_DB -c "SELECT count(*) FROM app_book;"
```


### Remarques : 
