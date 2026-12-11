import 'package:equatable/equatable.dart';

class SubscriptionPlanModel extends Equatable {
  final String id;
  final String name;
  final double price;
  final double finalPrice;
  final double discountPercent;
  final String currency;
  final String billingPeriod;
  final int properties;
  final int staff;
  final List<String> features;
  final bool isPopular;

  const SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.price,
    required this.finalPrice,
    required this.discountPercent,
    required this.currency,
    required this.billingPeriod,
    required this.properties,
    required this.staff,
    required this.features,
    required this.isPopular,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Subscription plan',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      finalPrice:
          (json['finalPrice'] as num?)?.toDouble() ??
          (json['amount'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'QR',
      billingPeriod: json['billingPeriod']?.toString() ?? 'Monthly',
      properties: (json['properties'] as num?)?.toInt() ?? 0,
      staff: (json['staff'] as num?)?.toInt() ?? 0,
      features: List<String>.from(json['features'] ?? const []),
      isPopular: json['isPopular'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'finalPrice': finalPrice,
    'discountPercent': discountPercent,
    'currency': currency,
    'billingPeriod': billingPeriod,
    'properties': properties,
    'staff': staff,
    'features': features,
    'isPopular': isPopular,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    finalPrice,
    discountPercent,
    currency,
    billingPeriod,
    properties,
    staff,
    features,
    isPopular,
  ];
}
