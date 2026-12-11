import 'package:flutter_test/flutter_test.dart';
import 'package:admin_mobile_app/core/utils/media_upload_limits.dart';

void main() {
  test('uses the 10 MB limit for images', () {
    expect(
      MediaUploadLimits.maxBytesFor('property-photo.jpg'),
      MediaUploadLimits.maxImageBytes,
    );
  });

  test('uses the 100 MB limit for common video extensions', () {
    expect(
      MediaUploadLimits.maxBytesFor('repair-proof.mp4'),
      MediaUploadLimits.maxVideoBytes,
    );
  });

  test('provides a size message for selected media', () {
    expect(
      MediaUploadLimits.limitMessage('repair-proof.mp4'),
      'Videos must be 100 MB or smaller.',
    );
  });
}
