import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/location_service.dart';
import '../models/pharmacy_model.dart';
import '../providers/pharmacy_provider.dart';

class PharmacyManagementScreen extends StatefulWidget {
  /// [embedded] = true → affiché dans le bottom tab du pharmacien.
  /// [embedded] = false → ouvert standalone (admin).
  final bool embedded;

  const PharmacyManagementScreen({super.key, this.embedded = false});

  @override
  State<PharmacyManagementScreen> createState() =>
      _PharmacyManagementScreenState();
}

class _PharmacyManagementScreenState
    extends State<PharmacyManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  int _observedProviderVersion = -1;

  late TextEditingController _nomCtrl;
  late TextEditingController _adresseCtrl;
  late TextEditingController _telephoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _regionCtrl;

  // Coordonnées GPS — gérées via le bouton, pas de champs texte bruts
  double? _latitude;
  double? _longitude;
  bool    _gpsLoading = false;

  late Map<String, TextEditingController> _horairesCtrls;
  late Map<String, bool> _joursOuverts;

  final List<String> _jours = const [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi',
    'Vendredi', 'Samedi', 'Dimanche',
  ];

  @override
  void initState() {
    super.initState();
    _hydrate(context.read<PharmacyProvider>().currentPharmacy);
  }

  void _hydrate(PharmacyModel p) {
    _nomCtrl       = TextEditingController(text: p.nom);
    _adresseCtrl   = TextEditingController(text: p.adresse);
    _telephoneCtrl = TextEditingController(text: p.telephone);
    _emailCtrl     = TextEditingController(text: p.email);
    _regionCtrl    = TextEditingController(text: p.region);
    _latitude      = p.latitude  != 0 ? p.latitude  : null;
    _longitude     = p.longitude != 0 ? p.longitude : null;
    _horairesCtrls = {
      for (final d in _jours)
        d: TextEditingController(text: p.horaires[d] ?? 'Fermé'),
    };
    _joursOuverts = {
      for (final d in _jours)
        d: (p.horaires[d] ?? 'Fermé').trim().toLowerCase() != 'fermé' &&
           (p.horaires[d] ?? 'Fermé').trim().toLowerCase() != 'ferme',
    };
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _adresseCtrl.dispose();
    _telephoneCtrl.dispose();
    _emailCtrl.dispose();
    _regionCtrl.dispose();
    for (final c in _horairesCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _captureGps() async {
    setState(() => _gpsLoading = true);
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _gpsLoading = false;
      if (result != null) {
        _latitude  = result.latitude;
        _longitude = result.longitude;
      }
    });
    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS non disponible. Vérifiez que la localisation est activée.'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PharmacyProvider>();
    provider.updateCurrentPharmacy(
      provider.currentPharmacy.copyWith(
        nom:       _nomCtrl.text.trim(),
        adresse:   _adresseCtrl.text.trim(),
        telephone: _telephoneCtrl.text.trim(),
        email:     _emailCtrl.text.trim(),
        region:    _regionCtrl.text.trim(),
        latitude:  _latitude  ?? provider.currentPharmacy.latitude,
        longitude: _longitude ?? provider.currentPharmacy.longitude,
        horaires: {
          for (final d in _jours)
            d: _joursOuverts[d]! ? _horairesCtrls[d]!.text.trim() : 'Fermé',
        },
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Pharmacie mise à jour avec succès.'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _reloadForm(PharmacyModel p) {
    _nomCtrl.text       = p.nom;
    _adresseCtrl.text   = p.adresse;
    _telephoneCtrl.text = p.telephone;
    _emailCtrl.text     = p.email;
    _regionCtrl.text    = p.region;
    _latitude           = p.latitude  != 0 ? p.latitude  : null;
    _longitude          = p.longitude != 0 ? p.longitude : null;
    for (final d in _jours) {
      _horairesCtrls[d]!.text = p.horaires[d] ?? 'Fermé';
      _joursOuverts[d] = (p.horaires[d] ?? 'Fermé').trim().toLowerCase() != 'fermé' &&
                         (p.horaires[d] ?? 'Fermé').trim().toLowerCase() != 'ferme';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PharmacyProvider>(
      builder: (context, provider, _) {
        final pharmacy = provider.currentPharmacy;

        if (_observedProviderVersion != provider.version) {
          _observedProviderVersion = provider.version;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _reloadForm(provider.currentPharmacy);
          });
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: widget.embedded
              ? null
              : AppBar(title: const Text('Gestion pharmacie')),
          body: Column(
            children: [
              // ── Header coloré (mode embedded uniquement) ─────────────
              if (widget.embedded)
                _buildEmbeddedHeader(pharmacy),

              // ── Corps scrollable ─────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sélecteur pharmacie (admin seulement)
                        if (!widget.embedded) ...[
                          _SectionCard(
                            icon: Icons.storefront_rounded,
                            title: 'Pharmacie active',
                            child: DropdownButtonFormField<String>(
                              initialValue: pharmacy.id,
                              items: provider.all
                                  .map((p) => DropdownMenuItem(
                                        value: p.id,
                                        child: Text('${p.nom} — ${p.region}'),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  provider.setActivePharmacy(v);
                                  _reloadForm(provider.currentPharmacy);
                                }
                              },
                              decoration: const InputDecoration(
                                labelText: 'Sélectionner une pharmacie',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // ── Résumé du jour ──────────────────────────────
                        _buildDaySummary(pharmacy),
                        const SizedBox(height: 16),

                        // ── Informations générales ──────────────────────
                        _SectionCard(
                          icon: Icons.info_outline_rounded,
                          title: 'Informations générales',
                          child: Column(
                            children: [
                              _field(_nomCtrl, 'Nom de la pharmacie',
                                  Icons.storefront_rounded),
                              const SizedBox(height: 12),
                              _field(_adresseCtrl, 'Adresse complète',
                                  Icons.location_on_outlined),
                              const SizedBox(height: 12),
                              _field(_regionCtrl, 'Région',
                                  Icons.map_outlined),
                              const SizedBox(height: 12),
                              _field(_telephoneCtrl, 'Téléphone',
                                  Icons.phone_outlined,
                                  keyboard: TextInputType.phone),
                              const SizedBox(height: 12),
                              _field(_emailCtrl, 'Email',
                                  Icons.email_outlined,
                                  keyboard: TextInputType.emailAddress,
                                  required: false),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── Position GPS ────────────────────────────────
                        _SectionCard(
                          icon: Icons.my_location_rounded,
                          title: 'Position GPS',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Permet aux visiteurs de calculer la distance et obtenir un itinéraire.',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              if (_latitude != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLighter
                                        .withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded,
                                          color: AppColors.success, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Lat: ${_latitude!.toStringAsFixed(5)}'
                                          '  |  Lon: ${_longitude!.toStringAsFixed(5)}',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _gpsLoading ? null : _captureGps,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(
                                        color: AppColors.primary),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  icon: _gpsLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.primary),
                                        )
                                      : const Icon(Icons.my_location_rounded),
                                  label: Text(_gpsLoading
                                      ? 'Localisation...'
                                      : _latitude != null
                                          ? 'Mettre à jour la position'
                                          : 'Capturer ma position GPS'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── Horaires hebdomadaires ──────────────────────
                        _SectionCard(
                          icon: Icons.schedule_rounded,
                          title: 'Horaires d\'ouverture',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Boutons rapides
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _applyWeekSchedule,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                      ),
                                      icon: const Icon(
                                          Icons.calendar_month_outlined,
                                          size: 16),
                                      label: const Text('Semaine std',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _closeAll,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primaryDark,
                                        side: const BorderSide(
                                            color: AppColors.primaryDark),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                      ),
                                      icon: const Icon(
                                          Icons.event_busy_outlined,
                                          size: 16),
                                      label: const Text('Tout fermer',
                                          style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ..._jours.map(_buildJourRow),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Bouton Enregistrer
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save_rounded),
                            label: const Text('Enregistrer les modifications'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Header embedded ────────────────────────────────────────────────────────

  Widget _buildEmbeddedHeader(PharmacyModel pharmacy) {
    final isOpen = pharmacy.estOuverte();
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmacy.nom,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      pharmacy.region,
                      style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.80),
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppColors.success.withValues(alpha: 0.90)
                      : Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isOpen ? 'Ouverte' : 'Fermée',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Résumé du jour ─────────────────────────────────────────────────────────

  Widget _buildDaySummary(PharmacyModel pharmacy) {
    final isOpen    = pharmacy.estOuverte();
    final horaire   = pharmacy.horaireDuJour();
    final nbOuverts = _jours
        .where((d) => _joursOuverts[d] ?? false)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLighter.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOpen
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'Ouverte maintenant' : 'Fermée actuellement',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  "Aujourd'hui : $horaire  ·  $nbOuverts/${_jours.length} jours ouverts",
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Ligne horaire par jour ─────────────────────────────────────────────────

  Widget _buildJourRow(String day) {
    final ouvert = _joursOuverts[day]!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: ouvert
            ? AppColors.white
            : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ouvert
              ? AppColors.primary.withValues(alpha: 0.20)
              : AppColors.divider,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(day,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ouvert
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    )),
              ),
              const Spacer(),
              Text(
                ouvert ? 'Ouvert' : 'Fermé',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ouvert ? AppColors.success : AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 6),
              Switch.adaptive(
                value: ouvert,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() {
                  _joursOuverts[day] = v;
                  if (!v) {
                    _horairesCtrls[day]!.text = 'Fermé';
                  } else if (_horairesCtrls[day]!.text.trim().toLowerCase() == 'fermé') {
                    _horairesCtrls[day]!.text = '08:00-20:00';
                  }
                }),
              ),
            ],
          ),
          if (ouvert)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextFormField(
                controller: _horairesCtrls[day],
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'Horaires (ex: 08:00-20:00)',
                  prefixIcon:
                      Icon(Icons.access_time, color: AppColors.primary, size: 18),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                validator: (v) {
                  if (!_joursOuverts[day]!) return null;
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Champ requis';
                  if (!RegExp(r'^\d{2}:\d{2}\s*-\s*\d{2}:\d{2}$').hasMatch(t)) {
                    return 'Format : HH:MM-HH:MM';
                  }
                  return null;
                },
              ),
            ),
        ],
      ),
    );
  }

  void _applyWeekSchedule() => setState(() {
        for (final d in _jours) {
          final weekend = d == 'Samedi' || d == 'Dimanche';
          _joursOuverts[d]       = !weekend;
          _horairesCtrls[d]!.text = weekend ? 'Fermé' : '08:00-20:00';
        }
      });

  void _closeAll() => setState(() {
        for (final d in _jours) {
          _joursOuverts[d]       = false;
          _horairesCtrls[d]!.text = 'Fermé';
        }
      });

  // ── Champ texte générique ──────────────────────────────────────────────────

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
    bool required = true,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null
          : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

// ── Section card ───────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String   title;
  final Widget   child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
