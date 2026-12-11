class MediaUploadLimits {
  static const int maxImageBytes = 10 * 1024 * 1024;
  static const int maxVideoBytes = 100 * 1024 * 1024;

  static const Set<String> _videoExtensions = {
    '3gp',
    'avi',
    'm4v',
    'mkv',
    'mov',
    'mp4',
    'mpeg',
    'mpg',
    'webm',
  };

  static int maxBytesFor(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return _videoExtensions.contains(extension) ? maxVideoBytes : maxImageBytes;
  }

  static String limitMessage(String fileName) {
    final maxBytes = maxBytesFor(fileName);
    final fileType =
        maxBytes == maxVideoBytes ? 'Videos' : 'Images and documents';
    final maxMegabytes = maxBytes ~/ (1024 * 1024);
    return '$fileType must be $maxMegabytes MB or smaller.';
  }
}
