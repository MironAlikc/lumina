import 'package:image_picker/image_picker.dart';
import 'package:lumina/features/receipts/domain/entities/scanned_receipt.dart';

abstract interface class IReceiptRepository {
  ScannedReceipt? parseFiscalQr(String raw);

  Future<ScannedReceipt?> scanFromSource(ImageSource source);
}
