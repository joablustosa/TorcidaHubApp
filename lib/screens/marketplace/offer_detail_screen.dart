import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../utils/marketplace_format.dart';
import '../../utils/whatsapp.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';
import 'marketplace_nav.dart';

class OfferDetailScreen extends StatefulWidget {
  final int offerId;
  final OfferItem? fallback;

  const OfferDetailScreen({
    super.key,
    required this.offerId,
    this.fallback,
  });

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  final _api = PublicApiService();
  OfferItem? _offer;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _offer = widget.fallback;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _offer == null;
      _error = null;
    });
    try {
      final offer = await _api.offerDetail(widget.offerId);
      if (!mounted) return;
      setState(() {
        _offer = offer;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_offer == null) {
          _error = e.toString();
        }
      });
    }
  }

  Future<void> _contact() async {
    final offer = _offer;
    if (offer == null) return;
    final ok = await openWhatsApp(
      phone: offer.whatsapp,
      message: 'Olá! Vi a oferta "${offer.title}" no EncontraFesta e gostaria de mais informações.',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o WhatsApp.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = _offer;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe da oferta')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : offer == null
              ? MarketplaceEmptyState(
                  message: _error ?? 'Oferta não encontrada.',
                  onReload: _load,
                )
              : ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
                        child: MarketplaceNetworkImage(
                          url: offer.photo,
                          height: 240,
                          width: double.infinity,
                          placeholderIcon: Icons.local_offer_outlined,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: MarketplaceColors.white,
                          borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
                          boxShadow: MarketplaceColors.cardShadow,
                        ),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${offer.kindName} · ${offer.categoryName}',
                            style: const TextStyle(
                              color: MarketplaceColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            offer.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: MarketplaceColors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            offer.price != null &&
                                    offer.price! > 0 &&
                                    offer.priceUnit.isNotEmpty
                                ? '${formatMoney(offer.price)} / ${offer.priceUnit}'
                                : formatMoney(offer.price, fallback: 'Consultar preço'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: MarketplaceColors.action,
                            ),
                          ),
                          if (offer.location.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.place_outlined,
                                    size: 18, color: MarketplaceColors.textSecondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    offer.location,
                                    style: const TextStyle(
                                      color: MarketplaceColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            'Vendido por ${offer.sellerName}',
                            style: const TextStyle(color: MarketplaceColors.textSecondary),
                          ),
                          if (offer.description.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              offer.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: MarketplaceColors.text,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          if (offer.whatsapp.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: MarketplaceColors.whatsapp,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: _contact,
                                icon: const Icon(Icons.chat),
                                label: const Text('Falar no WhatsApp'),
                              ),
                            ),
                          if (offer.listingId != null && offer.listingId! > 0) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => MarketplaceNav.openVenueById(
                                  context,
                                  offer.listingId!,
                                ),
                                child: const Text('Ver a casa'),
                              ),
                            ),
                          ],
                        ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
