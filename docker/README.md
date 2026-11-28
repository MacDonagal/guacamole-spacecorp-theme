# Instance Guacamole (Docker Compose)

Guacamole **1.6.0** + guacd + PostgreSQL 16, avec 2FA TOTP et le thème SpaceCorp.
Pensé pour être accessible **uniquement via Twingate** (aucune redirection de port).

## Prérequis

- Docker Engine + plugin Compose v2
- `openssl` (génération du mot de passe)

## Mise en route

1. Récupère ce dossier puis place-toi dedans :
```bash
cd docker
```

2. Copie le thème :
```bash
cp ../spacecorp-theme.jar guac-home/extensions/
```

3. Génère le schéma SQL (**indispensable** : sans lui, la connexion échoue) :
```bash
mkdir -p initdb && docker run --rm guacamole/guacamole:1.6.0 /opt/guacamole/bin/initdb.sh --postgresql > initdb/initdb.sql
```

4. Crée le `.env` avec un mot de passe aléatoire :
```bash
echo "DB_PASSWORD=$(openssl rand -base64 24)" > .env
```

5. Lance la stack et suis les logs :
```bash
docker compose up -d
```
```bash
docker compose logs -f guacamole
```

6. Ouvre `http://IP-du-serveur:8080/` et connecte-toi avec **`guacadmin` / `guacadmin`**, puis scanne le QR code TOTP.

7. ⚠️ Crée ton propre compte admin (toutes les permissions), reconnecte-toi avec, puis **supprime `guacadmin`**.

> `initdb/` n'est lu par PostgreSQL qu'au **premier** démarrage (volume `guac-db` vide).
> Pour repartir de zéro : `docker compose down -v` (**efface la base**).

## Accès via Twingate

1. Console Twingate : ressource `IP-du-serveur`, port **8080/TCP**, limitée à ton groupe.
2. **Aucune** redirection de port sur la box.
3. Le plus sûr : connecteur Twingate **sur la même machine** et, dans `docker-compose.yml`, le port lié à `"127.0.0.1:8080:8080"`.

⚠️ Docker contourne `ufw` pour les ports publiés. Une règle `ufw deny 8080` ne suffit donc pas : lie le port à une IP précise ou filtre dans la chaîne iptables `DOCKER-USER`.

## Mise à jour

Le script `update.sh` fait tout : `git pull`, copie du jar, redémarrage de Guacamole **seulement si le thème a changé**, puis vérification que l'instance répond.

```bash
./update.sh
```

Options :

| Option | Effet |
|---|---|
| *(aucune)* | Met à jour le thème depuis GitHub |
| `--images` | Sauvegarde la base (`backups/`, 10 dernières gardées) puis met à jour les images Docker |
| `--no-pull` | Réinstalle le jar local sans `git pull` |

Après une mise à jour : **Ctrl+F5** dans le navigateur.

> Les versions de Guacamole sont figées (`1.6.0`) dans `docker-compose.yml` : `--images` n'applique que les correctifs des mêmes versions.
> Pour passer à une nouvelle version de Guacamole, change le tag **et** applique les scripts SQL d'upgrade fournis par Apache (voir la doc officielle).

### Restaurer une sauvegarde

Les sauvegardes contiennent les ordres `DROP ... IF EXISTS` : elles **remplacent** le contenu actuel de la base.

```bash
gunzip -c backups/guacamole-AAAAMMJJ-HHMMSS.sql.gz | docker compose exec -T postgres psql -U guacamole_user -d guacamole_db
```
```bash
docker compose restart guacamole
```

## Non testé

Ce compose n'a pas été lancé tel quel. Le thème a été validé sur Guacamole 1.6.0 (Tomcat), mais pas les variables `POSTGRESQL_*` / `WEBAPP_CONTEXT` de l'image Docker.
En cas d'erreur, regarde `docker compose logs guacamole`.
