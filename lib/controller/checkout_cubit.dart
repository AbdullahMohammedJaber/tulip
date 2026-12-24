import 'package:tulip/controller/checkout_state.dart';
import 'package:tulip/core/models/address_model.dart';
import 'package:tulip/core/models/payment_model.dart';
import 'package:tulip/core/server/http_helper.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/utils/enum/enum_servicev.dart';
import 'package:tulip/utils/global_function/validation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final HttpClient _httpClient;

  CheckoutCubit({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient(),
      super(const CheckoutState());

  Future<void> loadAddresses() async {
    emit(state.copyWith(isLoadingAddresses: true));
    final result = await _httpClient.request<List<AddressModel>>(
      path: ApiService.addresses,
      method: RequestMethode.GET.name,
      converter: (json) {
        final items = json is Map ? json['items'] : json;
        if (items is! List) return <AddressModel>[];
        return items
            .whereType<Map>()
            .map((item) => AddressModel.fromJson(Map.from(item)))
            .where((address) => address.id != 0)
            .toList();
      },
    );

    if (result.isSuccess) {
      emit(
        state.copyWith(
          isLoadingAddresses: false,
          addresses: result.data ?? const [],
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLoadingAddresses: false,
          errorMessage: result.message ?? 'unable_to_load',
        ),
      );
    }
  }

  Future<void> loadDeliveryAreas() async {
    emit(state.copyWith(isLoadingDeliveryAreas: true));
    final result = await _httpClient.request<List<DeliveryAreaModel>>(
      path: ApiService.deliveryAreas,
      method: RequestMethode.GET.name,
      converter: (json) {
        if (json is! List) return <DeliveryAreaModel>[];
        return json
            .whereType<Map>()
            .map((item) => DeliveryAreaModel.fromJson(Map.from(item)))
            .where((area) => area.isActive)
            .toList();
      },
    );

    emit(
      state.copyWith(
        isLoadingDeliveryAreas: false,
        deliveryAreas: result.isSuccess ? result.data ?? const [] : const [],
      ),
    );
  }

  Future<bool> addAddress(Map<String, dynamic> data) async {
    emit(state.copyWith(isAddingAddress: true));
    final result = await _httpClient.request<dynamic>(
      path: ApiService.addressCreate,
      method: RequestMethode.POST.name,
      data: data,
    );

    if (!result.isSuccess) {
      emit(
        state.copyWith(
          isAddingAddress: false,
          errorMessage: result.message ?? 'address_create_failed',
        ),
      );
      return false;
    }

    emit(state.copyWith(isAddingAddress: false, message: 'address_created'));
    await loadAddresses();
    return true;
  }

  /// Creates the order and returns the new order id on success, or `null`
  /// if the request failed.
  Future<int?> checkout({
    required int addressId,
    required String customerName,
    required String customerPhone,
    String couponCode = '',
    String notes = '',
  }) async {
    emit(state.copyWith(isCheckingOut: true));
    final result = await _httpClient.request<int>(
      path: ApiService.checkout,
      method: RequestMethode.POST.name,
      data: {
        'source': 2,
        'couponCode': couponCode,
        'customerName': customerName,
        'customerPhone': formatKuwaitPhoneNumber(customerPhone),
        'notes': notes,
        'address_Id': addressId,
      },
      converter: (json) => json is int ? json : int.tryParse('$json') ?? 0,
    );

    if (result.isSuccess) {
      emit(state.copyWith(isCheckingOut: false));
      return result.data;
    }

    emit(
      state.copyWith(
        isCheckingOut: false,
        errorMessage: result.message ?? 'checkout_failed',
      ),
    );
    return null;
  }

  /// Triggers the payment request for a just-created order. Returns the
  /// gateway's payment details (including the `payment_Url` to open in a
  /// WebView) on success, or `null` if the request failed.
  Future<PaymentInitResult?> createPayment({required int orderId}) async {
    emit(state.copyWith(isProcessingPayment: true));
    final result = await _httpClient.request<PaymentInitResult>(
      path: ApiService.createPayment,
      method: RequestMethode.POST.name,
      data: {'order_Id': orderId},
      converter:
          (json) => PaymentInitResult.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
    );

    if (!result.isSuccess) {
      emit(
        state.copyWith(
          isProcessingPayment: false,
          errorMessage: result.message ?? 'payment_failed',
        ),
      );
      return null;
    }

    emit(state.copyWith(isProcessingPayment: false));
    return result.data;
  }
}
