import 'package:tulip/core/models/address_model.dart';
import 'package:equatable/equatable.dart';

class CheckoutState extends Equatable {
  final bool isLoadingAddresses;
  final bool isAddingAddress;
  final bool isCheckingOut;
  final bool isProcessingPayment;
  final bool isLoadingDeliveryAreas;
  final List<AddressModel> addresses;
  final List<DeliveryAreaModel> deliveryAreas;
  final String? message;
  final String? errorMessage;

  const CheckoutState({
    this.isLoadingAddresses = false,
    this.isAddingAddress = false,
    this.isCheckingOut = false,
    this.isProcessingPayment = false,
    this.isLoadingDeliveryAreas = false,
    this.addresses = const [],
    this.deliveryAreas = const [],
    this.message,
    this.errorMessage,
  });

  bool get hasDefaultAddress => addresses.any((address) => address.isDefault);

  CheckoutState copyWith({
    bool? isLoadingAddresses,
    bool? isAddingAddress,
    bool? isCheckingOut,
    bool? isProcessingPayment,
    bool? isLoadingDeliveryAreas,
    List<AddressModel>? addresses,
    List<DeliveryAreaModel>? deliveryAreas,
    String? message,
    String? errorMessage,
  }) {
    return CheckoutState(
      isLoadingAddresses: isLoadingAddresses ?? this.isLoadingAddresses,
      isAddingAddress: isAddingAddress ?? this.isAddingAddress,
      isCheckingOut: isCheckingOut ?? this.isCheckingOut,
      isProcessingPayment: isProcessingPayment ?? this.isProcessingPayment,
      isLoadingDeliveryAreas:
          isLoadingDeliveryAreas ?? this.isLoadingDeliveryAreas,
      addresses: addresses ?? this.addresses,
      deliveryAreas: deliveryAreas ?? this.deliveryAreas,
      message: message,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoadingAddresses,
    isAddingAddress,
    isCheckingOut,
    isProcessingPayment,
    isLoadingDeliveryAreas,
    addresses,
    deliveryAreas,
    message,
    errorMessage,
  ];
}
