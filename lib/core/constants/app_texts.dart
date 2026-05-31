// lib/core/constants/app_texts.dart
// Toutes les chaînes de texte statiques de l'application.

class AppTexts {
  AppTexts._();

  // Général
  static const String appName        = 'PharmaSN';
  static const String appTagline     = 'Votre pharmacie connectée';

  // Splash
  static const String splashTagline  = 'Trouvez vos médicaments partout au Sénégal';

  // Rôles
  static const String roleVisitor    = 'Visiteur';
  static const String rolePharmacist = 'Pharmacien';
  static const String roleAdmin      = 'Administrateur';

  static const String roleVisitorDesc    = 'Recherchez un médicament près de chez vous';
  static const String rolePharmacistDesc = 'Gérez votre stock et vos disponibilités';
  static const String roleAdminDesc      = 'Supervisez toutes les pharmacies';

  // Login
  static const String loginTitle    = 'Connexion';
  static const String emailLabel    = 'Adresse e-mail';
  static const String emailHint     = 'exemple@email.com';
  static const String passwordLabel = 'Mot de passe';
  static const String passwordHint  = '••••••••';
  static const String loginButton   = 'Se connecter';
  static const String loginFooter   = 'Pas encore de compte ? S\'inscrire';

  // Home pharmacien
  static const String homeTitle     = 'Mes médicaments';
  static const String homeSubtitle  = 'Stock disponible';
  static const String searchHint    = 'Rechercher un médicament…';

  // Visiteur
  static const String searchMedHint      = 'Quel médicament cherchez-vous ?';
  static const String gpsButtonLabel     = 'Utiliser ma position GPS';
  static const String gpsLocating        = 'Localisation en cours…';
  static const String noPharmacyFound    = 'Aucune pharmacie trouvée dans votre zone.';
  static const String suggestOtherRegion = 'Suggestions dans d\'autres régions';

  // Itinéraire
  static const String openInMaps        = 'Ouvrir dans Google Maps';
  static const String openInWaze        = 'Ouvrir dans Waze';
}
