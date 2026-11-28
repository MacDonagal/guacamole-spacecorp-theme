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
├── images/favicon-*.png   <- favicon SpaceCorp (32/64/144/180 px)
├── js/favicon.js          <- remplace l'icône d'onglet de Guacamole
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

## Déploiement (Docker)

Un compose complet (Guacamole 1.6.0 + guacd + PostgreSQL + 2FA TOTP + ce thème) est fourni dans [`docker/`](docker/) : voir [`docker/README.md`](docker/README.md).

Install classique (Tomcat) : copie le jar dans `/etc/guacamole/extensions/` puis redémarre Tomcat.

Vide le cache navigateur (Ctrl+F5) après chaque mise à jour du thème.

## Captures

Prises sur Guacamole 1.6.0 (authentification PostgreSQL) avec le thème chargé :

| Login | Accueil | Menu de connexion |
|---|---|---|
| ![Login](screenshots/01-login.png) | ![Accueil](screenshots/03-accueil.png) | ![Menu](screenshots/07-menu-connexion.png) |

| Utilisateurs | Connexions | Modifier une connexion |
|---|---|---|
| ![Utilisateurs](screenshots/09-admin-utilisateurs.png) | ![Connexions](screenshots/10-admin-connexions.png) | ![Modifier](screenshots/12-modifier-connexion.png) |

Les autres captures sont dans [`screenshots/`](screenshots/).

## Favicon

L'icône d'onglet est remplacée par l'emblème SpaceCorp via `js/favicon.js`, qui décore le service `iconService` de Guacamole.
Pendant une session, Guacamole affiche toujours la miniature de l'écran distant ; l'emblème revient en quittant la connexion.
