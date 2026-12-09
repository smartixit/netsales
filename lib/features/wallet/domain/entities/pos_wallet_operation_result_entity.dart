import 'package:netsales/core/domain/value_object.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_log_entity.dart';

/// نتيجة عملية مالية مع رسالة النجاح الأصلية التي أعادها الخادم.
class PosWalletOperationResultEntity extends ValueObject {
  const PosWalletOperationResultEntity({
    required this.wallet,
    required this.message,
    this.log,
  });

  final PosWalletEntity wallet;
  final String message;
  final PosWalletLogEntity? log;

  @override
  List<Object?> get props => [wallet, message, log];
}
