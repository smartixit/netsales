import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/profile/domain/entities/profile_security_params.dart';
import 'package:netsales/features/profile/domain/repositories/profile_repository.dart';
import 'package:netsales/features/profile/domain/usecases/profile_security_use_cases.dart';
import 'package:netsales/features/profile/presentation/controllers/profile_2fa_controller.dart';

class _ProfileRepositoryStub implements ProfileRepository {
  int requestCount = 0;
  bool failRequest = false;
  final List<ToggleTwoFactorParams> toggleRequests = [];

  @override
  Future<void> requestTwoFactorOtp() async {
    requestCount++;
    if (failRequest) throw Exception('OTP request failed');
  }

  @override
  Future<void> toggleTwoFactor(ToggleTwoFactorParams params) async {
    toggleRequests.add(params);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _ProfileRepositoryStub repository;
  late Profile2faController controller;

  setUp(() async {
    Get.testMode = true;
    await Get.reset();
    repository = _ProfileRepositoryStub();
    controller = Profile2faController(
      requestTwoFactorOtpUseCase: RequestTwoFactorOtpUseCase(repository),
      toggleTwoFactorUseCase: ToggleTwoFactorUseCase(repository),
    );
    Get.put<Profile2faController>(controller);
  });

  tearDown(() async {
    await Get.reset();
  });

  group('Profile 2FA OTP lifecycle', () {
    test('requests the initial OTP and starts the cooldown', () async {
      final requested = await controller.requestOtpForEnable();

      expect(requested, isTrue);
      expect(repository.requestCount, 1);
      expect(controller.canResend.value, isFalse);
      expect(controller.hasPendingOtp.value, isTrue);
      expect(controller.cooldownSeconds.value, 60);
      expect(controller.isRequestingOtp.value, isFalse);
    });

    test('reopens a pending OTP flow without sending another code', () async {
      await controller.requestOtpForEnable();
      final secondRequest = await controller.requestOtpForEnable();

      expect(secondRequest, isTrue);
      expect(repository.requestCount, 1);
      expect(controller.hasPendingOtp.value, isTrue);
    });

    test('keeps resend available after a failed OTP request', () async {
      repository.failRequest = true;

      final requested = await controller.requestOtpForEnable();

      expect(requested, isFalse);
      expect(repository.requestCount, 1);
      expect(controller.isRequestingOtp.value, isFalse);
      expect(controller.canResend.value, isTrue);
      expect(controller.hasPendingOtp.value, isFalse);
    });

    test('reset starts a clean activation flow', () async {
      controller.otpController.text = '123456';
      await controller.requestOtpForEnable();

      controller.resetEnableFlow();

      expect(controller.otpController.text, isEmpty);
      expect(controller.cooldownSeconds.value, 0);
      expect(controller.canResend.value, isTrue);
    });
  });
}
