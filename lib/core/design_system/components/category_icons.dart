import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The themes of the category icon picker, in its order.
enum CategoryIconGroup {
  home,
  food,
  transport,
  health,
  leisure,
  shopping,
  work,
  finance,
  other,
}

/// Maps the Lucide names categories store (kebab-case) to icons.
///
/// The maps are const so icon tree shaking keeps only these glyphs. They
/// hold the icons of the default categories (server
/// `internal/domain/category_defaults.go`) and the picker's set, by theme;
/// the 3D icons PR draws its art behind this API. The server takes any
/// kebab-case name, so a name another client stored may be missing here:
/// it shows as [fallback].
abstract final class CategoryIcons {
  static const IconData fallback = LucideIcons.tag300;

  /// The picker's icons by theme, in display order. Every default
  /// category's icon is among them, and every name is in [byName].
  static const Map<CategoryIconGroup, List<String>> groups = {
    CategoryIconGroup.home: [
      'house',
      'sofa',
      'lamp',
      'bed',
      'key-round',
      'hammer',
      'wrench',
      'plug',
      'droplets',
      'flame',
      'wifi',
      'zap',
    ],
    CategoryIconGroup.food: [
      'shopping-cart',
      'utensils',
      'coffee',
      'pizza',
      'apple',
      'beer',
      'wine',
      'croissant',
    ],
    CategoryIconGroup.transport: [
      'car',
      'bus',
      'train-front',
      'bike',
      'fuel',
      'plane',
      'ship',
      'square-parking',
    ],
    CategoryIconGroup.health: [
      'heart-pulse',
      'pill',
      'stethoscope',
      'dumbbell',
      'sparkles',
      'scissors',
      'baby',
    ],
    CategoryIconGroup.leisure: [
      'party-popper',
      'film',
      'music',
      'gamepad-2',
      'ticket',
      'book-open',
      'tv',
      'palette',
      'camera',
    ],
    CategoryIconGroup.shopping: [
      'shopping-bag',
      'shirt',
      'gift',
      'smartphone',
      'watch',
      'gem',
    ],
    CategoryIconGroup.work: [
      'briefcase',
      'laptop',
      'graduation-cap',
      'pencil',
      'building-2',
    ],
    CategoryIconGroup.finance: [
      'landmark',
      'wallet',
      'piggy-bank',
      'credit-card',
      'banknote',
      'coins',
      'trending-up',
      'receipt',
      'percent',
      'rotate-ccw',
      'hand-heart',
      'circle-plus',
    ],
    CategoryIconGroup.other: [
      'paw-print',
      'repeat',
      'circle-ellipsis',
      'tag',
      'globe',
      'heart',
      'star',
      'users',
      'leaf',
    ],
  };

  static const Map<String, IconData> byName = {
    // home
    'house': LucideIcons.house300,
    'sofa': LucideIcons.sofa300,
    'lamp': LucideIcons.lamp300,
    'bed': LucideIcons.bed300,
    'key-round': LucideIcons.keyRound300,
    'hammer': LucideIcons.hammer300,
    'wrench': LucideIcons.wrench300,
    'plug': LucideIcons.plug300,
    'droplets': LucideIcons.droplets300,
    'flame': LucideIcons.flame300,
    'wifi': LucideIcons.wifi300,
    'zap': LucideIcons.zap300,
    // food
    'shopping-cart': LucideIcons.shoppingCart300,
    'utensils': LucideIcons.utensils300,
    'coffee': LucideIcons.coffee300,
    'pizza': LucideIcons.pizza300,
    'apple': LucideIcons.apple300,
    'beer': LucideIcons.beer300,
    'wine': LucideIcons.wine300,
    'croissant': LucideIcons.croissant300,
    // transport
    'car': LucideIcons.car300,
    'bus': LucideIcons.bus300,
    'train-front': LucideIcons.trainFront300,
    'bike': LucideIcons.bike300,
    'fuel': LucideIcons.fuel300,
    'plane': LucideIcons.plane300,
    'ship': LucideIcons.ship300,
    'square-parking': LucideIcons.squareParking300,
    // health
    'heart-pulse': LucideIcons.heartPulse300,
    'pill': LucideIcons.pill300,
    'stethoscope': LucideIcons.stethoscope300,
    'dumbbell': LucideIcons.dumbbell300,
    'sparkles': LucideIcons.sparkles300,
    'scissors': LucideIcons.scissors300,
    'baby': LucideIcons.baby300,
    // leisure
    'party-popper': LucideIcons.partyPopper300,
    'film': LucideIcons.film300,
    'music': LucideIcons.music300,
    'gamepad-2': LucideIcons.gamepad2300,
    'ticket': LucideIcons.ticket300,
    'book-open': LucideIcons.bookOpen300,
    'tv': LucideIcons.tv300,
    'palette': LucideIcons.palette300,
    'camera': LucideIcons.camera300,
    // shopping
    'shopping-bag': LucideIcons.shoppingBag300,
    'shirt': LucideIcons.shirt300,
    'gift': LucideIcons.gift300,
    'smartphone': LucideIcons.smartphone300,
    'watch': LucideIcons.watch300,
    'gem': LucideIcons.gem300,
    // work
    'briefcase': LucideIcons.briefcase300,
    'laptop': LucideIcons.laptop300,
    'graduation-cap': LucideIcons.graduationCap300,
    'pencil': LucideIcons.pencil300,
    'building-2': LucideIcons.building2300,
    // finance
    'landmark': LucideIcons.landmark300,
    'wallet': LucideIcons.wallet300,
    'piggy-bank': LucideIcons.piggyBank300,
    'credit-card': LucideIcons.creditCard300,
    'banknote': LucideIcons.banknote300,
    'coins': LucideIcons.coins300,
    'trending-up': LucideIcons.trendingUp300,
    'receipt': LucideIcons.receipt300,
    'percent': LucideIcons.percent300,
    'rotate-ccw': LucideIcons.rotateCcw300,
    'hand-heart': LucideIcons.handHeart300,
    'circle-plus': LucideIcons.circlePlus300,
    // other
    'paw-print': LucideIcons.pawPrint300,
    'repeat': LucideIcons.repeat300,
    'circle-ellipsis': LucideIcons.circleEllipsis300,
    'tag': LucideIcons.tag300,
    'globe': LucideIcons.globe300,
    'heart': LucideIcons.heart300,
    'star': LucideIcons.star300,
    'users': LucideIcons.users300,
    'leaf': LucideIcons.leaf300,
  };

  /// The icon named [name], or [fallback] for a name this build lacks.
  static IconData resolve(String name) => byName[name] ?? fallback;
}
