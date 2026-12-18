import 'package:image_picker/image_picker.dart';
import 'package:lumina/features/receipts/domain/entities/scanned_receipt.dart';

abstract interface class IReceiptRepository {
  ScannedReceipt? parseFiscalQr(String raw);

  ScannedReceipt parseReceiptText(
    String raw, {
    ScannedReceiptSource source = ScannedReceiptSource.ocr,
  });

  String? suggestCategoryId(String lineName);

  Future<ScannedReceipt?> scanFromSource(ImageSource source);

  Future<ScannedReceipt> parseReceiptImagePath(String path);
}
