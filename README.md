# Nginx CI Demo — TP CI/CD (Niveau 1)

Projet Nginx minimal avec une pipeline d'intégration continue (CI) sur GitHub Actions.

## Schéma de la pipeline

```
Déclenchement manuel (workflow_dispatch)
        │
        ▼
┌─────────────────┐   ┌──────────────────────┐   ┌──────────────┐   ┌────────────────────┐
│   Checkout      │ → │ Vérif. fichiers      │ → │ Build Docker │ → │ Test conf Nginx    │
│ (récupère code) │   │ (Dockerfile, conf,   │   │ (image)      │   │ (nginx -t)         │
│                 │   │  index.html)         │   │              │   │                    │
└─────────────────┘   └──────────────────────┘   └──────────────┘   └────────────────────┘
```

Si une étape échoue, la pipeline s'arrête et passe en rouge ❌.

## Contenu du dépôt

| Fichier | Rôle |
|---|---|
| `index.html` | Page web servie par Nginx |
| `nginx.conf` | Configuration du serveur Nginx (port 80, racine web) |
| `Dockerfile` | Construit une image Nginx contenant la conf et la page |
| `.github/workflows/ci.yml` | Pipeline CI GitHub Actions |

## Explication de la pipeline (`ci.yml`)

- **`on: workflow_dispatch`** → le **trigger** : la pipeline se lance manuellement depuis l'onglet *Actions* de GitHub (exigence du Niveau 1 : "workflow build manuel").
- **`jobs:`** → un seul **job** `build-test`, qui tourne sur une machine virtuelle Ubuntu (`runs-on: ubuntu-latest`).
- **`steps:`** → les étapes exécutées dans l'ordre :
  1. **Checkout** : l'**action** `actions/checkout` clone le dépôt sur la VM (sans ça, la VM est vide).
  2. **Vérification des fichiers** : `test -f` vérifie que `Dockerfile`, `nginx.conf` et `index.html` existent. Si un fichier manque, `test -f` retourne un code d'erreur ≠ 0 → l'étape échoue → la pipeline échoue.
  3. **Build** : `docker build` construit l'image à partir du `Dockerfile`. Une erreur dans le Dockerfile fait échouer cette étape.
  4. **Test de configuration** : `docker run --rm nginx-ci-demo nginx -t` lance un conteneur éphémère qui exécute `nginx -t`, la commande de validation de la syntaxe de configuration Nginx. Si `nginx.conf` est invalide, la commande renvoie une erreur → pipeline rouge.

## Comment lancer la pipeline

1. Pousser le projet sur GitHub.
2. Aller dans **Actions** → **CI Nginx - Niveau 1** → **Run workflow**.

## Test d'échec volontaire (exigé par le TP)

Pour vérifier que la pipeline détecte bien les erreurs, casser volontairement la conf, par exemple dans `nginx.conf` :

```nginx
listen 80    # ← point-virgule supprimé
```

Relancer la pipeline : l'étape "Tester la configuration Nginx" échoue car `nginx -t` détecte l'erreur de syntaxe. Capturer l'écran (pipeline rouge), puis remettre le `;` et relancer (pipeline verte).

## Tester en local (optionnel)

```bash
docker build -t nginx-ci-demo .
docker run -d --name nginx-test -p 8080:80 nginx-ci-demo
# Ouvrir http://localhost:8080
docker rm -f nginx-test
```

## Questions probables du prof — réponses rapides

**Q : C'est quoi la différence entre CI et CD ?**
La CI (intégration continue) vérifie automatiquement que le code peut être intégré sans casser le projet : build, tests, validation. La CD (livraison/déploiement continu) prend une version validée par la CI et l'envoie vers un environnement (staging, prod). Ici on ne fait que de la CI.

**Q : Pourquoi `nginx -t` et pas juste lancer le serveur ?**
`nginx -t` valide uniquement la syntaxe et la cohérence de la configuration sans démarrer le serveur : c'est rapide, sans effet de bord, parfait pour de la CI.

**Q : Pourquoi `--rm` dans `docker run --rm` ?**
Le conteneur est supprimé automatiquement après exécution : pas de déchets sur la machine de CI (reproductibilité).

**Q : C'est quoi `workflow_dispatch` ?**
Un trigger manuel : la pipeline ne se lance que quand on clique sur "Run workflow". Le Niveau 2 demande de remplacer ça par `push` et `pull_request` sur `main`.

**Q : Que se passe-t-il si une étape échoue ?**
Les étapes suivantes ne s'exécutent pas et le workflow est marqué en échec. C'est le principe : on bloque l'intégration d'un code cassé.

**Q : Pourquoi Docker ici ?**
L'image embarque Nginx + conf + page : le même artefact tourne à l'identique partout (reproductibilité, "ça marche sur ma machine" éliminé).

**Q : Où sont les secrets ?**
Il n'y en a aucun dans ce projet — et c'est voulu : aucun mot de passe/token ne doit apparaître dans le code, les logs ou le repo.
