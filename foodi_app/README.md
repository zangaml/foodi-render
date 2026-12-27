# FOODI — application mobile Flutter (client)

## Lancer (Windows)

Prérequis : Flutter SDK récent (`flutter doctor`), un émulateur Android ou un téléphone,
et le backend FOODI démarré sur le port 8080.

```powershell
cd foodi_app
flutter create . --org ml.foodi --platforms=android,ios   # ajoute les dossiers natifs
flutter pub get
flutter analyze
flutter test
flutter run
```

`flutter create .` conserve les fichiers déjà présents.

Téléphone réel (même Wi-Fi que le PC) :

```powershell
flutter run --dart-define=API_BASE_URL=http://IP_DU_PC:8080
```
L'adresse peut aussi être changée dans l'application (icône serveur à l'écran de connexion).
Autorisez le port 8080 dans le pare-feu Windows si le téléphone n'atteint pas l'API.

HTTP non chiffré n'est autorisé qu'en **debug** (`android/app/src/debug/AndroidManifest.xml`).
Avant publication : servir l'API en HTTPS et ajouter la permission `INTERNET` dans
`android/app/src/main/AndroidManifest.xml`.

Comptes : créez un compte dans l'application. Des restaurants de démonstration existent si le
backend est lancé avec le profil `dev` (voir son README).

## État de la maquette

Figma a été lu en **structure seulement** (textes, positions, tailles). Couleurs, polices et
images n'ont pas été vues :
- couleurs provisoires dans `lib/theme.dart` ;
- images à exporter dans `assets/images/` (voir `LISEZ-MOI.txt`) ;
- les écrans Page1, Page2, Page3 et Pages 5 n'exposaient aucun calque : connexion,
  inscription et mot de passe oublié sont une conception provisoire.

## Écarts volontaires avec la maquette

| Maquette | Application | Raison |
|---|---|---|
| Paiement Wave | affiché, désactivé | l'API ne connaît pas Wave |
| « Votre livreur arrive dans 5 min » | nom, téléphone et dernière position | l'API ne calcule pas de durée |
| Filtres Fast-food, Pizza, Burgers | types réels des restaurants | données de l'API |
| Adresses | enregistrées sur le téléphone | pas de route d'adresses dans l'API |

## Hors périmètre

Application côté client uniquement : pas d'écrans restaurateur, livreur ni administrateur.
Pas de carte ni de GPS.
