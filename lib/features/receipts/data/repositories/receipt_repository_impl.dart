import 'package:image_picker/image_picker.dart';
import 'package:lumina/features/receipts/data/services/fiscal_qr_service.dart';
import 'package:lumina/features/receipts/data/services/receipt_ocr_service.dart';
import 'package:lumina/features/receipts/domain/entities/scanned_receipt.dart';
import 'package:lumina/features/receipts/domain/repositories/receipt_repository.dart';

class ReceiptRepositoryImpl implements IReceiptRepository {
  ReceiptRepositoryImpl({ReceiptOcrService? ocrService})
      : _ocrService = ocrService ?? ReceiptOcrService();

  final ReceiptOcrService _ocrService;

  @override
  ScannedReceipt? parseFiscalQr(String raw) => FiscalQrService.parse(raw);

  @override
  Future<ScannedReceipt?> scanFromSource(ImageSource source) {
    return _ocrService.pickAndParse(source);
  }
}
