# Dely

Appli de vidéos courtes (Flutter + Supabase). Tous les fichiers sont à la **racine** du dépôt :
le workflow `.github/workflows/build.yml` les range automatiquement avant de compiler.

## Rangement automatique

| Nom du fichier | Dossier final |
|---|---|
| `main.dart` | `lib/` |
| `env.dart` | `lib/config/` |
| `*_theme.dart` | `lib/theme/` |
| `*_service.dart`, `repository.dart` | `lib/data/` |
| `common.dart` | `lib/widgets/` |
| `shell.dart`, `*_screen.dart` | `lib/screens/` |
| `*.png` | `assets/` |

## Mise en route

1. Crée un **nouveau projet Supabase**.
2. Supabase > SQL Editor : colle et exécute `supabase_schema.sql`.
3. Ouvre `env.dart` et mets ton **URL** et ta **clé anon** (Project Settings > API).
4. Supabase > Authentication > URL Configuration > Redirect URLs : ajoute `dely://login-callback`.
5. Pour Google : Authentication > Providers > Google (client ID et secret Google Cloud).
6. Envoie tous les fichiers sur GitHub (branche `main`) : l'APK se construit dans l'onglet **Actions** (artefact `Dely-apk`).

## Icône

Ajoute `icon.png` et `icon_fg.png` à la racine : l'icône est générée automatiquement au build.
