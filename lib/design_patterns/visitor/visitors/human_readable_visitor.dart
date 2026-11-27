import '../../../helpers/helpers.dart';
import '../directory.dart';
import '../files/index.dart';
import '../ivisitor.dart';

class HumanReadableVisitor implements IVisitor {
  const HumanReadableVisitor();

  @override
  String getTitle() => 'تصدير كنص';

  @override
  String visitAudioFile(AudioFile file) {
    final fileInfo = <String, String>{
      'النوع': 'صوت',
      'الألبوم': file.albumTitle,
      'الامتداد': file.fileExtension,
      'الحجم': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  @override
  String visitDirectory(Directory directory) {
    final buffer = StringBuffer();

    for (final file in directory.files) {
      buffer.write(file.accept(this));
    }

    return buffer.toString();
  }

  @override
  String visitImageFile(ImageFile file) {
    final fileInfo = <String, String>{
      'النوع': 'صورة',
      'الدقة': file.resolution,
      'الامتداد': file.fileExtension,
      'الحجم': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  @override
  String visitTextFile(TextFile file) {
    final fileContentPreview = file.content.length > 30 ? '${file.content.substring(0, 30)}...' : file.content;

    final fileInfo = <String, String>{
      'النوع': 'نص',
      'معاينة': fileContentPreview,
      'الامتداد': file.fileExtension,
      'الحجم': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  @override
  String visitVideoFile(VideoFile file) {
    final fileInfo = <String, String>{
      'النوع': 'فيديو',
      'المخرج': file.directedBy,
      'الامتداد': file.fileExtension,
      'الحجم': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  String _formatFile(String title, Map<String, String> fileInfo) {
    final buffer = StringBuffer();

    buffer.write('$title:\n');

    for (final entry in fileInfo.entries) {
      buffer.write('${entry.key}: ${entry.value}'.indentAndAddNewLine(2));
    }

    return buffer.toString();
  }
}
