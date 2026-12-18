import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/constants/legal_links.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_palette.dart';
import 'package:lumina/core/widgets/lumina_snack_bar.dart';
import 'package:lumina/features/pro/data/pro_service.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/l10n/app_localizations.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.highlight});

  /// The feature that opened the paywall, shown first and highlighted.
  final ProFeature? highlight;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final ProService _service = sl<ProService>();

  List<Package>? _packages;
  Package? _selected;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<Package> packages;
    try {
      packages = await _service.packages();
    } catch (e) {
      debugPrint('Offerings failed: $e');
      packages = const [];
    }
    if (!mounted) return;
    setState(() {
      _packages = packages;
      _selected = packages
              .where((p) => p.packageType == PackageType.annual)
              .firstOrNull ??
          packages.firstOrNull;
    });
  }

  Future<void> _buy() async {
    final package = _selected;
    if (package == null || _busy) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final pro = context.read<ProCubit>();
    setState(() => _busy = true);
    try {
      if (await _service.purchase(package)) {
        pro.markPro();
        HapticFeedback.heavyImpact();
        LuminaSnackBar.show(
          messenger,
          icon: Icons.workspace_premium_rounded,
          iconColor: LuminaColors.warning,
          message: loc.proThanks,
        );
        if (mounted) context.pop();
      }
    } on PlatformException catch (e) {
      debugPrint('Purchase failed: $e');
      LuminaSnackBar.show(messenger, message: loc.proPurchaseFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final pro = context.read<ProCubit>();
    setState(() => _busy = true);
    try {
      final restored = await _service.restore();
      if (restored) {
        pro.markPro();
        LuminaSnackBar.show(messenger, message: loc.proRestored);
        if (mounted) context.pop();
      } else {
        LuminaSnackBar.show(messenger, message: loc.proNothingToRestore);
      }
    } catch (e) {
      debugPrint('Restore failed: $e');
      LuminaSnackBar.show(messenger, message: loc.proUnavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isPro = context.watch<ProCubit>().state;

    final features = [
      (
        ProFeature.monobank,
        Icons.sync_alt_rounded,
        loc.proFeatureMono,
        loc.proFeatureMonoHint
      ),
      (
        ProFeature.receipts, Icons.document_scanner_rounded,
        loc.proFeatureReceipts,
        // Photo recognition is iOS-only; Android scans the fiscal QR.
        Theme.of(context).platform == TargetPlatform.iOS
            ? loc.proFeatureReceiptsHint
            : loc.proFeatureReceiptsHintQr
      ),
      (
        ProFeature.budgets,
        Icons.pie_chart_outline_rounded,
        loc.proFeatureBudgets,
        loc.proFeatureBudgetsHint
      ),
      (
        ProFeature.backup,
        Icons.cloud_sync_rounded,
        loc.proFeatureBackup,
        loc.proFeatureBackupHint
      ),
    ]..sort((a, b) {
        // The feature the user tapped goes first.
        if (a.$1 == widget.highlight) return -1;
        if (b.$1 == widget.highlight) return 1;
        return 0;
      });

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                children: [
                  Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            LuminaColors.accent,
                            LuminaColors.accentDeep
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.proTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: palette.textMain,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPro ? loc.proActiveHint : loc.proSubtitle,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 15, color: palette.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  for (final f in features)
                    _FeatureRow(
                      icon: f.$2,
                      title: f.$3,
                      hint: f.$4,
                      highlighted: f.$1 == widget.highlight && !isPro,
                    ),
                  const SizedBox(height: 16),
                  if (isPro)
                    _ActiveBadge(text: loc.proActive)
                  else if (_packages == null)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_packages!.isEmpty)
                    Text(
                      loc.proUnavailable,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.textSecondary),
                    )
                  else
                    ..._packageCards(loc),
                ],
              ),
            ),
            if (!isPro)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _selected == null || _busy ? null : _buy,
                        style: FilledButton.styleFrom(
                          backgroundColor: LuminaColors.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                loc.proContinue,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed:
                          _busy || !_service.isAvailable ? null : _restore,
                      child: Text(loc.proRestore),
                    ),
                    Text(
                      loc.proLegal,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    // Wraps onto two lines on narrow phones instead of
                    // overflowing.
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _LegalLink(
                          label: loc.legalTerms,
                          url: LegalLinks.terms,
                        ),
                        Text(
                          '·',
                          style: TextStyle(color: palette.textSecondary),
                        ),
                        _LegalLink(
                          label: loc.legalPrivacy,
                          url: LegalLinks.privacy,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _packageCards(AppLocalizations loc) {
    final locale = Localizations.localeOf(context).toString();
    final packages = _packages!;
    final monthly =
        packages.where((p) => p.packageType == PackageType.monthly).firstOrNull;

    String title(Package p) => switch (p.packageType) {
          PackageType.annual => loc.proYearly,
          PackageType.monthly => loc.proMonthly,
          PackageType.lifetime => loc.proLifetime,
          _ => p.storeProduct.title,
        };

    String price(Package p) {
      final s = p.storeProduct.priceString;
      return switch (p.packageType) {
        PackageType.annual => loc.proPerYear(s),
        PackageType.monthly => loc.proPerMonth(s),
        _ => s,
      };
    }

    String? note(Package p) {
      if (p.packageType != PackageType.annual) return null;
      final product = p.storeProduct;
      final perMonth = NumberFormat.simpleCurrency(
        locale: locale,
        name: product.currencyCode,
      ).format(product.price / 12);
      return loc.proYearlyMonthly(perMonth);
    }

    int? save(Package p) {
      if (p.packageType != PackageType.annual || monthly == null) return null;
      final full = monthly.storeProduct.price * 12;
      if (full <= 0) return null;
      final percent = ((1 - p.storeProduct.price / full) * 100).round();
      return percent > 0 ? percent : null;
    }

    bool trial(Package p) => p.storeProduct.introductoryPrice?.price == 0;

    return [
      for (final p in packages)
        _PackageCard(
          title: title(p),
          price: price(p),
          note: note(p),
          badge: save(p) == null ? null : loc.proSave('${save(p)}'),
          trial: trial(p) ? loc.proFreeTrial : null,
          selected: identical(p, _selected),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selected = p);
          },
        ),
    ];
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.hint,
    required this.highlighted,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted ? LuminaColors.accent : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: LuminaColors.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: palette.textMain,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.note,
    this.badge,
    this.trial,
  });

  final String title;
  final String price;
  final String? note;
  final String? badge;
  final String? trial;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected
            ? LuminaColors.accent.withValues(alpha: 0.08)
            : palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? LuminaColors.accent : palette.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? LuminaColors.accent : palette.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: palette.textMain,
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: LuminaColors.accent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                badge!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (note != null || trial != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (trial != null) trial!,
                            if (note != null) note!,
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  price,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: palette.textMain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LuminaColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded, color: LuminaColors.success),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: LuminaColors.success,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => LegalLinks.open(url),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 36),
        textStyle: const TextStyle(
          fontSize: 12,
          decoration: TextDecoration.underline,
        ),
      ),
      child: Text(label),
    );
  }
}
