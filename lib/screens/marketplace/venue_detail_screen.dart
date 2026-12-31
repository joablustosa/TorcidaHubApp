import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../utils/marketplace_format.dart';
import '../../utils/whatsapp.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';

class VenueDetailScreen extends StatefulWidget {
  final int venueId;
  final VenueListItem? fallback;

  const VenueDetailScreen({
    super.key,
    required this.venueId,
    this.fallback,
  });

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  final _api = PublicApiService();
  VenueDetail? _detail;
  bool _loading = true;
  String? _error;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.fallback != null) {
      _detail = VenueDetail.fromListItem(widget.fallback!);
    }
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _detail == null;
      _error = null;
    });
    try {
      final detail = await _api.venueDetail(widget.venueId, fallback: widget.fallback);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
        _imageIndex = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_detail == null) _error = e.toString();
      });
    }
  }

  Future<void> _contact() async {
    final detail = _detail;
    if (detail == null) return;
    final ok = await openWhatsApp(
      phone: detail.item.whatsapp,
      message:
          'Olá! Vi a casa "${detail.item.name}" no EncontraFesta e gostaria de mais informações.',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o WhatsApp.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(title: const Text('Casa de festas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : detail == null
              ? MarketplaceEmptyState(
                  message: _error ?? 'Casa de festas não encontrada.',
                  onReload: _load,
                )
              : ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
                        child: detail.images.isNotEmpty
                            ? SizedBox(
                                height: 240,
                                child: PageView.builder(
                                  itemCount: detail.images.length,
                                  onPageChanged: (index) => setState(() => _imageIndex = index),
                                  itemBuilder: (_, index) => MarketplaceNetworkImage(
                                    url: detail.images[index],
                                    height: 240,
                                    width: double.infinity,
                                    placeholderIcon: Icons.celebration_outlined,
                                  ),
                                ),
                              )
                            : const MarketplaceNetworkImage(
                                url: '',
                                height: 200,
                                width: double.infinity,
                                placeholderIcon: Icons.celebration_outlined,
                              ),
                      ),
                    ),
                    if (detail.images.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${_imageIndex + 1} / ${detail.images.length}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: MarketplaceColors.textSecondary,
                            fontSize: 12,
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
                            detail.item.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: MarketplaceColors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatMoney(detail.item.price),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: MarketplaceColors.action,
                            ),
                          ),
                          if (detail.item.capacity != null && detail.item.capacity! > 0) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Capacidade: ${detail.item.capacity} pessoas',
                              style: const TextStyle(color: MarketplaceColors.textSecondary),
                            ),
                          ],
                          if (detail.item.location.isNotEmpty || detail.address.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.place_outlined,
                                    size: 18, color: MarketplaceColors.textSecondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    detail.address.isNotEmpty
                                        ? detail.address
                                        : detail.item.location,
                                    style: const TextStyle(
                                      color: MarketplaceColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (detail.description.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              detail.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: MarketplaceColors.text,
                              ),
                            ),
                          ],
                          if (detail.amenities.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Comodidades',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: MarketplaceColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: detail.amenities
                                  .map(
                                    (item) => Chip(
                                      label: Text(item),
                                      backgroundColor: MarketplaceColors.white,
                                      side: const BorderSide(color: MarketplaceColors.border),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (detail.packages.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Pacotes',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: MarketplaceColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...detail.packages.map(
                              (pack) => Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: MarketplaceColors.background,
                                  borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pack.name,
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    if (pack.description.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          pack.description,
                                          style: const TextStyle(
                                            color: MarketplaceColors.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatMoney(pack.price),
                                      style: const TextStyle(
                                        color: MarketplaceColors.action,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          if (detail.item.whatsapp.isNotEmpty)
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
                            )
                          else if (detail.phone.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => openExternalUrl('tel:${detail.phone}'),
                                icon: const Icon(Icons.phone),
                                label: Text('Ligar ${detail.phone}'),
                              ),
                            ),
                        ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
