# SpaceCorp Theme pour Apache Guacamole

Extension de thème (CSS + logo + nom de l'appli) pour Guacamole 1.5.x / 1.6.x.

## Contenu

```
spacecorp-theme.jar          <- l'extension prête à déployer
src/
├── guac-manifest.json     <- déclaration de l'extension
├── css/theme.css          <- le thème (couleurs dans :root)
├── images/spacecorp-*.svg <- emblème + wordmark (clair/foncé)
├── images/background.svg  <- motif de fond
└── translations/{en,fr}.json  <- nom de l'appli (APP.NAME)
```

## Personnaliser

1. Couleurs : modifie les variables `--hl-*` en haut de `src/css/theme.css`.
2. Logos : remplace `src/images/spacecorp-emblem.svg` / `spacecorp-wordmark-light.svg` (garde le même nom, ou adapte le manifest + la CSS).
3. Nom affiché : `src/translations/fr.json` et `en.json`.
4. Recompile le .jar (c'est un simple zip) :

```bash
cd src && rm -f ../spacecorp-theme.jar && zip -r ../spacecorp-theme.jar guac-manifest.json css images translations
```

## Déploiement (Docker, image officielle guacamole/guacamole)

```yaml
services:
  guacd:
    image: guacamole/guacd:1.6.0
    restart: unless-stopped

  guacamole:
    image: guacamole/guacamole:1.6.0
    restart: unless-stopped
    depends_on: [guacd]
    environment:
      GUACD_HOSTNAME: guacd
      GUACAMOLE_HOME: /guac-home     # sert de "modèle" copié au démarrage
      TOTP_ENABLED: "true"           # 2FA conseillé
      # + ta config DB (POSTGRESQL_* ou MYSQL_*)
    volumes:
      - ./guac-home:/guac-home:ro
    ports:
      - "8080:8080"
```

Place le jar dans `./guac-home/extensions/spacecorp-theme.jar`, puis :

```bash
docker compose up -d --force-recreate guacamole
```

Install classique (Tomcat) : copie le jar dans `/etc/guacamole/extensions/` puis redémarre Tomcat.

Vide le cache navigateur (Ctrl+F5) après chaque mise à jour du thème.

## Captures

Prises sur Guacamole 1.6.0 avec le thème chargé :

| Login | Accueil | Menu de connexion |
|---|---|---|
| ![Login](screenshots/01-login.png) | ![Accueil](screenshots/03-accueil.png) | ![Menu](screenshots/07-menu-connexion.png) |

Les autres captures sont dans [`screenshots/`](screenshots/).
