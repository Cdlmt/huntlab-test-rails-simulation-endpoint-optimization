# Test Technique : Optimisation d'Endpoint de Simulation (Rails)

## Contexte

Climb est une startup fintech qui construit un Espace Personnel permettant aux clients de créer des simulations financières personnalisées (réduction d'impôts, optimisation d'épargne, planification retraite).

Un endpoint critique `POST /api/v1/simulations` permet de créer une simulation et déclenche une synchronisation avec le CRM Salesforce pour que les conseillers financiers puissent adapter leur suivi client.

Le code actuel est en production mais rencontre plusieurs problèmes :

- ⚠️ **Performance** : Temps de réponse élevés sur certains profils utilisateurs (problèmes de requêtes N+1)
- ⚠️ **Fiabilité** : Bogues sporadiques quand l'API CRM est lente ou indisponible
- ⚠️ **Duplications** : Création de doublons lors de re-soumissions côté frontend
- ⚠️ **Maintenabilité** : Peu de tests et dépendances externes non isolées

## Objectif

Améliorer la **fiabilité**, **performance** et **qualité** du flux de création de simulation avec un minimum de refactoring à fort impact, des tests RSpec complets et une intégration externe correctement mockée.

Vous devez transformer ce code en production fragile en un endpoint robuste et performant.

## Contraintes techniques

- **Framework** : Ruby on Rails 7.1 (API mode)
- **Base de données** : PostgreSQL
- **Jobs asynchrones** : Sidekiq / ActiveJob
- **Cache / Idempotency** : Redis
- **Tests** : RSpec, FactoryBot, WebMock
- **HTTP Client** : HTTParty

## Compétences évaluées

1. **Refactoring de code legacy** : Lecture et amélioration de code existant
2. **Performance** : Résolution de N+1, ajout d'index base de données
3. **Conception API robuste** : Idempotency, gestion d'erreurs cohérente
4. **Tests** : Request specs, unit specs, mocking d'intégrations externes
5. **Architecture** : Extraction de logique métier dans des services
6. **Sens produit** : Messages d'erreur clairs et codes HTTP appropriés

## Tâches à réaliser (60 minutes)

Priorisez dans l'ordre suivant :

### 1. Idempotency (fort impact / faible coût) ⭐

- Supporter l'en-tête `Idempotency-Key` sur `POST /api/v1/simulations`
- Stocker la réponse associée à la clé dans Redis (TTL 24h)
- Renvoyer la même réponse en cas de retry avec la même clé
- **Bonus** : Retourner 409 si la clé est réutilisée avec un corps de requête différent

### 2. Stabiliser l'intégration CRM ⭐⭐

- Déporter l'appel CRM dans un Job asynchrone (ActiveJob/Sidekiq)
- Ne plus bloquer la réponse HTTP avec un appel externe synchrone
- Ajouter des **timeouts** raisonnables dans `CrmClient`
- Implémenter un **retry exponentiel** limité (ex: 3 tentatives)
- Dans les tests, **mocker l'API externe** avec WebMock (1 succès, 1 timeout)

### 3. Performance & Clean Code ⭐⭐

- Supprimer le **N+1** (eager loading des associations)
- Déplacer le calcul de simulation dans un **service pur** (`Simulation::Compute`)
- Ajouter des **validations métier** utiles dans le modèle `Simulation`
- Ajouter un **index** sur la colonne la plus filtrée (ex: `user_id`)

### 4. Qualité & Tests ⭐⭐⭐

Rédiger 2-3 specs ciblées :

- **Request spec** : `POST /api/v1/simulations` - cas nominal + idempotency
- **Unit spec** : Service de calcul avec données simples
- **Mock spec** : Vérifier que la création enqueue un job, pas d'appel direct au CRM

Harmoniser les réponses d'erreur JSON :

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Le champ 'goal' est requis"
  }
}
```

## Livrables attendus

1. **Code modifié/créé** :

   - `app/controllers/api/v1/simulations_controller.rb` (idempotency, erreurs propres, enqueue job)
   - `app/models/simulation.rb` (validations)
   - `app/services/simulation/compute.rb` (calcul extrait)
   - `app/jobs/crm_sync_job.rb` (nouveau)
   - `app/services/crm_client.rb` (timeouts, retry)
   - `db/migrate/*_add_index_to_simulations_user_id.rb` (nouvelle migration)
   - Specs RSpec complètes

2. **Mini-rapport** (5-10 lignes) expliquant :
   - Vos choix techniques
   - Ce que vous feriez ensuite (observabilité, JSON Schema, rate limiting)

## Instructions de démarrage

### Installation

```bash
# Cloner le dépôt
git clone <repository_url>
cd rails-simulation-endpoint-optimization

# Installer les dépendances
bundle install

# Copier le fichier d'environnement
cp .env.example .env

# Configurer la base de données
rails db:create db:migrate db:seed

# Lancer Redis (requis pour idempotency et Sidekiq)
redis-server

# Lancer Sidekiq (dans un autre terminal)
bundle exec sidekiq

# Lancer le serveur Rails
rails server
```

### Tester l'endpoint

```bash
# Récupérer l'ID utilisateur depuis les seeds
rails db:seed
# Note: L'output affichera "User ID for testing: X"

# Créer une simulation
curl -X POST http://localhost:3000/api/v1/simulations \
  -H "Content-Type: application/json" \
  -H "X-User-Id: 1" \
  -H "Idempotency-Key: unique-key-123" \
  -d '{
    "goal": "retirement",
    "risk_profile": "moderate"
  }'
```

### Lancer les tests

```bash
# Tous les tests
bundle exec rspec

# Un fichier spécifique
bundle exec rspec spec/requests/api/v1/simulations_spec.rb

# Avec détails
bundle exec rspec --format documentation
```

### Observer le N+1 (avant correction)

```bash
# Dans les logs Rails, vous verrez plusieurs requêtes SQL
# une par investment au lieu d'une seule requête avec JOIN
tail -f log/development.log
```

## Structure du projet

```
app/
├── controllers/
│   └── api/v1/
│       └── simulations_controller.rb  # Controller "gras" à refactorer
├── models/
│   ├── simulation.rb                  # Sans validations (à ajouter)
│   ├── user.rb
│   └── investment.rb
├── services/
│   └── crm_client.rb                  # Appel HTTP naïf (à améliorer)
└── jobs/                              # À créer
    └── crm_sync_job.rb

db/
└── migrate/
    ├── *_create_users.rb
    ├── *_create_investments.rb
    └── *_create_simulations.rb        # Index manquants

spec/
├── requests/api/v1/
│   └── simulations_spec.rb            # Test minimal (à enrichir)
└── factories/
    ├── users.rb
    ├── investments.rb
    └── simulations.rb
```

## Critères d'évaluation

| Critère                             | Poids |
| ----------------------------------- | ----- |
| Idempotency fonctionnelle           | 20%   |
| Job asynchrone CRM + timeouts       | 20%   |
| Résolution N+1 + index DB           | 20%   |
| Extraction service + validations    | 15%   |
| Tests RSpec (request + unit + mock) | 20%   |
| Qualité code + messages d'erreur    | 5%    |

## Temps estimé

**60 minutes** - Ne cherchez pas la perfection, priorisez les tâches à fort impact.

## Ressources

- [Rails Active Job Guide](https://guides.rubyonrails.org/active_job_basics.html)
- [WebMock Documentation](https://github.com/bblimke/webmock)
- [RSpec Request Specs](https://rspec.info/features/6-0/rspec-rails/request-specs/request-spec/)
- [Redis Ruby Client](https://github.com/redis/redis-rb)

## Questions

Pour toute question ou clarification, contactez : **yhanis@huntlab.tech**

---

**Bon courage ! 🚀**
