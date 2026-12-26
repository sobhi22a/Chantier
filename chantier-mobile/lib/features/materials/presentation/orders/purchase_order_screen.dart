import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/to_order_screen.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouvre un lien externe (WhatsApp) ; `false` si rien ne peut l'ouvrir.
typedef LinkOpener = Future<bool> Function(Uri uri);

Future<bool> openExternalLink(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Un bon de commande en entier (**en ligne**) : fournisseur, chantier, demandes commandees avec
/// leur livraison prevue, total (avec `Prices.View`). Le texte du bon (sans prix) se copie ou
/// s'envoie au fournisseur par WhatsApp (`SupplierPhone.View`). Memes informations que la page du
/// bon du back-office ; l'impression papier n'a pas de sens sur telephone.
class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({
    required this.remote,
    required this.siteId,
    required this.purchaseOrderId,
    this.openLink = openExternalLink,
    super.key,
  });

  final OrdersRemote remote;
  final String siteId;
  final String purchaseOrderId;
  final LinkOpener openLink;

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  api.PurchaseOrderDetailResponse? _order;
  ApiException? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final order = await widget.remote.purchaseOrder(
        widget.siteId,
        widget.purchaseOrderId,
      );
      if (!mounted) return;
      setState(() {
        _order = order;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  /// Texte envoye au fournisseur : numero, date, chantier et quantites avec leur unite, jamais de prix.
  String _shareText(AppLocalizations l10n, api.PurchaseOrderDetailResponse o) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final site = (arabic ? o.siteNameAr : null) ?? o.siteName;
    return [
      l10n.purchaseOrderShareHeader(o.number, Formatters.date(o.orderDate)),
      l10n.purchaseOrderShareSite('${o.siteCode} · $site'),
      for (final line in o.lines)
        () {
          final expected = line.order?.expectedDeliveryDate;
          final row = l10n.purchaseOrderShareLine(
            line.product.name ?? line.product.freeName ?? '',
            orderQuantityText(l10n, line.quantity),
          );
          return expected == null
              ? row
              : '$row (${l10n.purchaseOrderShareExpected(Formatters.date(expected))})';
        }(),
    ].join('\n');
  }

  Future<void> _copy(
    AppLocalizations l10n,
    api.PurchaseOrderDetailResponse o,
  ) async {
    await Clipboard.setData(ClipboardData(text: _shareText(l10n, o)));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.purchaseOrderCopied)));
  }

  Future<void> _whatsapp(
    AppLocalizations l10n,
    api.PurchaseOrderDetailResponse o,
    String number,
  ) => widget.openLink(
    Uri.https('wa.me', '/$number', {'text': _shareText(l10n, o)}),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final order = _order;
    final phone = order == null ? null : whatsappNumber(order.supplierPhone);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          order == null
              ? ''
              : Formatters.isolateLtr(l10n.purchaseOrderTitle(order.number)),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            children: [
              if (_error != null) CashLoadError(error: _error!, onRetry: _load),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (order != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (order.supplierName != null)
                          Text(
                            Formatters.isolateName(order.supplierName!),
                            style: theme.textTheme.titleLarge,
                          ),
                        Text(
                          '${l10n.purchaseOrderSite} : '
                          '${Formatters.isolateLtr(order.siteCode)} · '
                          '${Formatters.isolateName((arabic ? order.siteNameAr : null) ?? order.siteName)}',
                        ),
                        Text(
                          '${l10n.orderDate} : '
                          '${Formatters.isolateLtr(Formatters.date(order.orderDate))}',
                        ),
                        if (order.commercial != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              l10n.purchaseOrderTotal(
                                cashMoneyText(order.commercial!.total),
                              ),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.purchaseOrderLines,
                  style: theme.textTheme.titleMedium,
                ),
                for (final line in order.lines)
                  Card(
                    child: ListTile(
                      title: Text(orderProductName(l10n, line.product, arabic)),
                      subtitle: Text(
                        '${orderQuantityText(l10n, line.quantity)}\n'
                        '${Formatters.isolateLtr(line.number)}'
                        '${line.order?.expectedDeliveryDate == null ? '' : ' · ${l10n.orderExpectedDate} ${Formatters.isolateLtr(Formatters.date(line.order!.expectedDeliveryDate!))}'}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _copy(l10n, order),
                  icon: const Icon(Icons.copy_outlined),
                  label: Text(l10n.purchaseOrderCopy),
                ),
                if (phone != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: FilledButton.icon(
                      onPressed: () => _whatsapp(l10n, order, phone),
                      icon: const Icon(Icons.send_outlined),
                      label: Text(l10n.purchaseOrderWhatsapp),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
