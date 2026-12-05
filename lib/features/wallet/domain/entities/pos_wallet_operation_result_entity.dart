import 'package:equatable/equatable.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';

/// نتيجة عملية مالية مع رسالة النجاح الأصلية التي أعادها الخادم.
class PosWalletOperationResultEntity extends Equatable {
  const PosWalletOperationResultEntity({
    required this.wallet,
    required this.message,
  });

  final PosWalletEntity wallet;
  final String message;

  @override
  List<Object?> get props => [wallet, message];
}
