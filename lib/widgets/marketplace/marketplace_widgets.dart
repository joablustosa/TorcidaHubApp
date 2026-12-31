import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../utils/marketplace_format.dart';

class MarketplaceEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onReload;
  final IconData icon;

  const MarketplaceEmptyState({
    super.key,
    required this.message,
    this.onReload,
    this.icon = Icons.storefront_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: MarketplaceColors.white,
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
            boxShadow: MarketplaceColors.cardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: MarketplaceColors.chipSelected,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 30, color: MarketplaceColors.action),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MarketplaceColors.textSecondary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              if (onReload != null) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onReload,
                  child: const Text('Recarregar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class MarketplaceNetworkImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final IconData placeholderIcon;

  const MarketplaceNetworkImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _placeholder();
    }
    return Image.network(
      url,
      height: height,
      width: width,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (_, __, ___) => _placeholder(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _placeholder(loading: true);
      },
    );
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      height: height,
      width: width,
      color: MarketplaceColors.mutedFill,
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(placeholderIcon, color: MarketplaceColors.textSecondary),
    );
  }
}

class MarketplaceSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSubmit;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  const MarketplaceSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSubmit,
    this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MarketplaceColors.white,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
        boxShadow: MarketplaceColors.cardShadow,
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: (_) => onSubmit(),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: MarketplaceColors.white,
          prefixIcon: const Icon(Icons.search_rounded, color: MarketplaceColors.textSecondary),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: MarketplaceColors.action,
                foregroundColor: MarketplaceColors.white,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              onPressed: onSubmit,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
            borderSide: const BorderSide(color: MarketplaceColors.action, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class MarketplaceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const MarketplaceChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? MarketplaceColors.action : MarketplaceColors.white,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
              border: Border.all(
                color: selected ? MarketplaceColors.action : MarketplaceColors.border,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? MarketplaceColors.white : MarketplaceColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VenueCard extends StatelessWidget {
  final VenueListItem venue;
  final VoidCallback onTap;
  final double? width;

  const VenueCard({
    super.key,
    required this.venue,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: MarketplaceColors.card,
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
          boxShadow: MarketplaceColors.cardShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(MarketplaceColors.radiusMd),
                  ),
                  child: Stack(
                    children: [
                      MarketplaceNetworkImage(
                        url: venue.photo,
                        height: 132,
                        width: double.infinity,
                        placeholderIcon: Icons.celebration_outlined,
                      ),
                      if (venue.sponsored)
                        const Positioned(
                          left: 10,
                          top: 10,
                          child: _SponsoredBadge(),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venue.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.25,
                          color: MarketplaceColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (venue.location.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: MarketplaceColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                venue.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MarketplaceColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (venue.capacity != null && venue.capacity! > 0)
                            Text(
                              '${venue.capacity} pessoas',
                              style: const TextStyle(
                                fontSize: 12,
                                color: MarketplaceColors.textSecondary,
                              ),
                            ),
                          const Spacer(),
                          Text(
                            formatMoney(venue.price),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: MarketplaceColors.action,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class OfferCard extends StatelessWidget {
  final OfferItem offer;
  final VoidCallback onTap;

  const OfferCard({
    super.key,
    required this.offer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MarketplaceColors.card,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
        boxShadow: MarketplaceColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(MarketplaceColors.radiusMd),
                ),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: MarketplaceNetworkImage(
                        url: offer.photo,
                        width: double.infinity,
                        placeholderIcon: Icons.local_offer_outlined,
                      ),
                    ),
                    if (offer.sponsored)
                      const Positioned(
                        left: 10,
                        top: 10,
                        child: _SponsoredBadge(),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${offer.kindName} · ${offer.categoryName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: MarketplaceColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      offer.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MarketplaceColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      offer.price != null && offer.price! > 0 && offer.priceUnit.isNotEmpty
                          ? '${formatMoney(offer.price)} / ${offer.priceUnit}'
                          : formatMoney(offer.price),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MarketplaceColors.action,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdBannerStrip extends StatelessWidget {
  final List<PortalAd> ads;
  final void Function(PortalAd ad) onTap;

  const AdBannerStrip({
    super.key,
    required this.ads,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (ads.isEmpty) return const SizedBox.shrink();
    final ad = ads.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
          boxShadow: MarketplaceColors.cardShadow,
        ),
        child: InkWell(
          onTap: () => onTap(ad),
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
            child: SizedBox(
              height: 148,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MarketplaceNetworkImage(
                    url: ad.image,
                    placeholderIcon: Icons.campaign_outlined,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xB31F1F1F),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PATROCINADO',
                            style: TextStyle(
                              color: MarketplaceColors.sponsored,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            ad.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: MarketplaceColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (ad.location.isNotEmpty)
                            Text(
                              ad.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SponsoredBadge extends StatelessWidget {
  const _SponsoredBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: MarketplaceColors.sponsored,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusPill),
      ),
      child: const Text(
        'Patrocinado',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: MarketplaceColors.text,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: MarketplaceColors.text,
              ),
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: const Text('Ver tudo'),
            ),
        ],
      ),
    );
  }
}
