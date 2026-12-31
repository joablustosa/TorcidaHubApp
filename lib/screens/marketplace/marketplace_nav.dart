import 'package:flutter/material.dart';
import '../../models/marketplace_models.dart';
import '../../utils/whatsapp.dart';
import 'offer_detail_screen.dart';
import 'venue_detail_screen.dart';

class MarketplaceNav {
  static Future<void> openGestao(BuildContext context) {
    return Navigator.of(context, rootNavigator: true).pushNamed('/gestao');
  }

  static void openVenue(
    BuildContext context,
    VenueListItem venue,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VenueDetailScreen(venueId: venue.id, fallback: venue),
      ),
    );
  }

  static void openVenueById(BuildContext context, int id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VenueDetailScreen(venueId: id),
      ),
    );
  }

  static void openOffer(BuildContext context, OfferItem offer) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfferDetailScreen(offerId: offer.id, fallback: offer),
      ),
    );
  }

  static void openOfferById(BuildContext context, int id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OfferDetailScreen(offerId: id),
      ),
    );
  }

  static Future<void> openAd(BuildContext context, PortalAd ad) async {
    if (ad.listingId != null && ad.listingId! > 0) {
      openVenueById(context, ad.listingId!);
      return;
    }
    final match = RegExp(r'casa-festa/(\d+)').firstMatch(ad.link);
    if (match != null) {
      openVenueById(context, int.parse(match.group(1)!));
      return;
    }
    if (ad.link.startsWith('http://') || ad.link.startsWith('https://')) {
      await openExternalUrl(ad.link);
    }
  }
}
