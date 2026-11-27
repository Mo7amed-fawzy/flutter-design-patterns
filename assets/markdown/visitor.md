## مخطط الكلاس

![مخطط كلاس الزائر](resource:assets/images/visitor/visitor.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط **الزائر**:

![مخطط تنفيذ نمط الزائر](resource:assets/images/visitor/visitor_implementation.png)

`IFile` بيعرّف واجهة مشتركة لكلاسات `File` و`Directory`:

- `getSize()` - بيرجّع حجم الملف؛
- `render()` - بيرسم واجهة المكوّن؛
- `accept()` - بيحوّل الطلب لزائر.

كلاس `File` بينفّذ الميثودز `getSize()` و`render()`، وكمان فيه الخصائص `title` و`fileExtension` و`size` و`icon`.

`AudioFile` و`ImageFile` و`TextFile` و`VideoFile` كلاسات ملفات محددة بتنفّذ الميثود `accept()` من الواجهة `IFile` وبتحمل معلومات إضافية عن كل نوع ملف.

`Directory` بينفّذ نفس الميثودز المطلوبة زي `File`، بس كمان فيه الخصائص `title` و`level` و`isInitiallyExpanded` وقائمة `files` اللي فيها كائنات `IFile`. وبيعرّف كمان الميثود `addFile()` اللي بتسمح بإضافة كائنات `IFile` للمجلد (قائمة `files`). وزي ما بيحصل في كلاسات الملفات المحددة، الميثود `accept()` متنفّذة هنا كمان.

`IVisitor` بيعرّف واجهة مشتركة لكلاسات الزائر المحددة:

- `getTitle()` - بيرجّع عنوان الزائر اللي بيُستخدم في الواجهة؛
- `visitDirectory()` - بيعرّف ميثود زيارة لكلاس `Directory`؛
- `visitAudioFile()` - بيعرّف ميثود زيارة لكلاس `AudioFile`؛
- `visitImageFile()` - بيعرّف ميثود زيارة لكلاس `ImageFile`؛
- `visitTextFile()` - بيعرّف ميثود زيارة لكلاس `TextFile`؛
- `visitVideoFile()` - بيعرّف ميثود زيارة لكلاس `VideoFile`.

`HumanReadableVisitor` و`XmlVisitor` كلاسات زائر محددة بتنفّذ ميثودز الزيارة لكل نوع ملف.

`VisitorExample` فيه قائمة زوار بينفّذوا الواجهة `IVisitor`، والهيكل المركّب للملفات. الزائر المختار بيُستخدم لتنسيق هيكل الملفات الظاهر كنص وتقديمه للواجهة.

### IFile

واجهة بعرّف ميثودز لازم الملفات والمجلدات المحددة تنفّذها. الواجهة كمان بعرّف الميثود `accept()` اللي بتُستخدم في تنفيذ نمط الزائر.

```dart
abstract interface class IFile {
  int getSize();
  Widget render(BuildContext context);
  String accept(IVisitor visitor);
}
```

### File

تنفيذ محدد للواجهة `IFile`. في كلاس `File`، الميثود `getSize()` بترجّع حجم الملف بس، و`render()` بترجّع ويدجت الواجهة بتاع الملف اللي بيُستخدم في شاشة المثال.

```dart
abstract class File extends StatelessWidget implements IFile {
  final String title;
  final String fileExtension;
  final int size;
  final IconData icon;

  const File({
    required this.title,
    required this.fileExtension,
    required this.size,
    required this.icon,
  });

  @override
  int getSize() => size;

  @override
  Widget render(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: LayoutConstants.paddingS),
      child: ListTile(
        title: Text(
          '$title.$fileExtension',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        leading: Icon(icon),
        trailing: Text(
          FileSizeConverter.bytesToString(size),
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.black54),
        ),
        dense: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => render(context);
}
```

### كلاسات الملفات المحددة

كل كلاسات أنواع الملفات المحددة بتنفّذ الميثود `accept()` اللي بتحوّل الطلب للميثود المناسبة في الزائر.

- `AudioFile` - كلاس ملف محدد بيمثّل نوع الملف الصوتي وفيه خاصية إضافية اسمها `albumTitle`.

```dart
class AudioFile extends File {
  const AudioFile({
    required this.albumTitle,
    required super.title,
    required super.fileExtension,
    required super.size,
  }) : super(icon: Icons.music_note);

  final String albumTitle;

  @override
  String accept(IVisitor visitor) => visitor.visitAudioFile(this);
}
```

- `ImageFile` - كلاس ملف محدد بيمثّل نوع ملف الصورة وفيه خاصية إضافية اسمها `resolution`.

```dart
class ImageFile extends File {
  const ImageFile({
    required this.resolution,
    required super.title,
    required super.fileExtension,
    required super.size,
  }) : super(icon: Icons.image);

  final String resolution;

  @override
  String accept(IVisitor visitor) => visitor.visitImageFile(this);
}
```

- `TextFile` - كلاس ملف محدد بيمثّل نوع الملف النصي وفيه خاصية إضافية اسمها `content`.

```dart
class TextFile extends File {
  const TextFile({
    required this.content,
    required super.title,
    required super.fileExtension,
    required super.size,
  }) : super(icon: Icons.description);

  final String content;

  @override
  String accept(IVisitor visitor) => visitor.visitTextFile(this);
}
```

- `VideoFile` - كلاس ملف محدد بيمثّل نوع ملف الفيديو وفيه خاصية إضافية اسمها `directedBy`.

```dart
class VideoFile extends File {
  const VideoFile({
    required this.directedBy,
    required super.title,
    required super.fileExtension,
    required super.size,
  }) : super(icon: Icons.movie);

  final String directedBy;

  @override
  String accept(IVisitor visitor) => visitor.visitVideoFile(this);
}
```

### Directory

تنفيذ محدد للواجهة `IFile`. زي ما بيحصل في كلاس `File`، الميثود `render()` بترجّع ويدجت الواجهة بتاع المجلد اللي بيُستخدم في شاشة المثال. بس في الكلاس ده الميثود `getSize()` بتحسب حجم المجلد باستدعاء الميثود `getSize()` لكل عنصر في قائمة `files` وجمع النتائج. والكلاس كمان بينفّذ الميثود `accept()` اللي بتحوّل الطلب للميثود المناسبة في الزائر للمجلد.

```dart
class Directory extends StatelessWidget implements IFile {
  final String title;
  final int level;
  final bool isInitiallyExpanded;

  final List<IFile> _files = [];
  List<IFile> get files => _files;

  Directory({
    required this.title,
    required this.level,
    this.isInitiallyExpanded = false,
  });

  void addFile(IFile file) => _files.add(file);

  @override
  int getSize() {
    var sum = 0;

    for (final file in _files) {
      sum += file.getSize();
    }

    return sum;
  }

  @override
  Widget render(BuildContext context) {
    return Theme(
      data: ThemeData(
        expansionTileTheme: Theme.of(context)
            .expansionTileTheme
            .copyWith(iconColor: Colors.black, textColor: Colors.black),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: LayoutConstants.paddingS),
        child: ExpansionTile(
          leading: const Icon(Icons.folder),
          title: Text('$title (${FileSizeConverter.bytesToString(getSize())})'),
          initiallyExpanded: isInitiallyExpanded,
          children: _files.map((IFile file) => file.render(context)).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => render(context);

  @override
  String accept(IVisitor visitor) => visitor.visitDirectory(this);
}
```

### IVisitor

واجهة بعرّف ميثودز لازم كل الزوار المحددين ينفّذوها.

```dart
abstract interface class IVisitor {
  String getTitle();
  String visitDirectory(Directory directory);
  String visitAudioFile(AudioFile file);
  String visitImageFile(ImageFile file);
  String visitTextFile(TextFile file);
  String visitVideoFile(VideoFile file);
}
```

### الزوار المحددون

- `HumanReadableVisitor` - بينفّذ الزائر المحدد اللي بيقدّم معلومات كل نوع ملف بصيغة مفهومة للإنسان.

```dart
class HumanReadableVisitor implements IVisitor {
  const HumanReadableVisitor();

  @override
  String getTitle() => 'Export as text';

  @override
  String visitAudioFile(AudioFile file) {
    final fileInfo = <String, String>{
      'Type': 'Audio',
      'Album': file.albumTitle,
      'Extension': file.fileExtension,
      'Size': FileSizeConverter.bytesToString(file.getSize()),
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
      'Type': 'Image',
      'Resolution': file.resolution,
      'Extension': file.fileExtension,
      'Size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  @override
  String visitTextFile(TextFile file) {
    final fileContentPreview = file.content.length > 30
        ? '${file.content.substring(0, 30)}...'
        : file.content;

    final fileInfo = <String, String>{
      'Type': 'Text',
      'Preview': fileContentPreview,
      'Extension': file.fileExtension,
      'Size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile(file.title, fileInfo);
  }

  @override
  String visitVideoFile(VideoFile file) {
    final fileInfo = <String, String>{
      'Type': 'Video',
      'Directed by': file.directedBy,
      'Extension': file.fileExtension,
      'Size': FileSizeConverter.bytesToString(file.getSize()),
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
```

- `XmlVisitor` - بينفّذ الزائر المحدد اللي بيقدّم معلومات كل نوع ملف بصيغة XML.

```dart
class XmlVisitor implements IVisitor {
  const XmlVisitor();

  @override
  String getTitle() => 'Export as XML';

  @override
  String visitAudioFile(AudioFile file) {
    final fileInfo = <String, String>{
      'title': file.title,
      'album': file.albumTitle,
      'extension': file.fileExtension,
      'size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile('audio', fileInfo);
  }

  @override
  String visitDirectory(Directory directory) {
    final isRootDirectory = directory.level == 0;
    final buffer = StringBuffer();

    if (isRootDirectory) buffer.write('<files>\n');

    for (final file in directory.files) {
      buffer.write(file.accept(this));
    }

    if (isRootDirectory) buffer.write('</files>\n');

    return buffer.toString();
  }

  @override
  String visitImageFile(ImageFile file) {
    final fileInfo = <String, String>{
      'title': file.title,
      'resolution': file.resolution,
      'extension': file.fileExtension,
      'size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile('image', fileInfo);
  }

  @override
  String visitTextFile(TextFile file) {
    final fileContentPreview = file.content.length > 30
        ? '${file.content.substring(0, 30)}...'
        : file.content;

    final fileInfo = <String, String>{
      'title': file.title,
      'preview': fileContentPreview,
      'extension': file.fileExtension,
      'size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile('text', fileInfo);
  }

  @override
  String visitVideoFile(VideoFile file) {
    final fileInfo = <String, String>{
      'title': file.title,
      'directed_by': file.directedBy,
      'extension': file.fileExtension,
      'size': FileSizeConverter.bytesToString(file.getSize()),
    };

    return _formatFile('video', fileInfo);
  }

  String _formatFile(String type, Map<String, String> fileInfo) {
    final buffer = StringBuffer();

    buffer.write('<$type>'.indentAndAddNewLine(2));

    for (final entry in fileInfo.entries) {
      buffer.write(
        '<${entry.key}>${entry.value}</${entry.key}>'.indentAndAddNewLine(4),
      );
    }

    buffer.write('</$type>'.indentAndAddNewLine(2));

    return buffer.toString();
  }
}
```

### مثال

ويدجت `VisitorExample` فيه الميثود `buildMediaDirectory()` اللي بتبني هيكل الملفات للمثال. وكمان فيه قائمة زوار مختلفين وبيقدّمها لويدجت `FilesVisitorSelection` اللي بيتم اختيار فهرس زائر محدد فيه عن طريق تحفيز الميثود `setSelectedVisitorIndex()`.

لما بيتم تصدير معلومات الملفات وعرضها في النافذة المنبثقة عبر الميثود `showFilesDialog()`، ويدجت المثال مش فارق معاه الزائر المختار طول ما بينفّذ الواجهة `IVisitor`. الزائر المختار بيتطبّق على كل هيكل الملفات بإنه يتتمرّر كبارامتر للميثود `accept()`، وعشان كده بنجيب هيكل الملفات منسّق كنص ونقدّمه للنافذة `FilesDialog` اللي اتفتحت.

```dart
class VisitorExample extends StatefulWidget {
  const VisitorExample();

  @override
  _VisitorExampleState createState() => _VisitorExampleState();
}

class _VisitorExampleState extends State<VisitorExample> {
  final visitorsList = const [HumanReadableVisitor(), XmlVisitor()];

  late final IFile _rootDirectory;
  var _selectedVisitorIndex = 0;

  @override
  void initState() {
    super.initState();

    _rootDirectory = _buildMediaDirectory();
  }

  IFile _buildMediaDirectory() {
    final musicDirectory = Directory(title: 'Music', level: 1)
      ..addFile(
        const AudioFile(
          title: 'Darude - Sandstorm',
          albumTitle: 'Before the Storm',
          fileExtension: 'mp3',
          size: 2612453,
        ),
      )
      ..addFile(
        const AudioFile(
          title: 'Toto - Africa',
          albumTitle: 'Toto IV',
          fileExtension: 'mp3',
          size: 3219811,
        ),
      )
      ..addFile(
        const AudioFile(
          title: 'Bag Raiders - Shooting Stars',
          albumTitle: 'Bag Raiders',
          fileExtension: 'mp3',
          size: 3811214,
        ),
      );

    final moviesDirectory = Directory(title: 'Movies', level: 1)
      ..addFile(
        const VideoFile(
          title: 'The Matrix',
          directedBy: 'The Wachowskis',
          fileExtension: 'avi',
          size: 951495532,
        ),
      )
      ..addFile(
        const VideoFile(
          title: 'Pulp Fiction',
          directedBy: 'Quentin Tarantino',
          fileExtension: 'mp4',
          size: 1251495532,
        ),
      );

    final catPicturesDirectory = Directory(title: 'Cats', level: 2)
      ..addFile(
        const ImageFile(
          title: 'Cat 1',
          resolution: '640x480px',
          fileExtension: 'jpg',
          size: 844497,
        ),
      )
      ..addFile(
        const ImageFile(
          title: 'Cat 2',
          resolution: '1280x720px',
          fileExtension: 'jpg',
          size: 975363,
        ),
      )
      ..addFile(
        const ImageFile(
          title: 'Cat 3',
          resolution: '1920x1080px',
          fileExtension: 'png',
          size: 1975363,
        ),
      );

    final picturesDirectory = Directory(title: 'Pictures', level: 1)
      ..addFile(catPicturesDirectory)
      ..addFile(
        const ImageFile(
          title: 'Not a cat',
          resolution: '2560x1440px',
          fileExtension: 'png',
          size: 2971361,
        ),
      );

    final mediaDirectory = Directory(
      title: 'Media',
      level: 0,
      isInitiallyExpanded: true,
    )
      ..addFile(musicDirectory)
      ..addFile(moviesDirectory)
      ..addFile(picturesDirectory)
      ..addFile(Directory(title: 'New Folder', level: 1))
      ..addFile(
        const TextFile(
          title: 'Nothing suspicious there',
          content: 'Just a normal text file without any sensitive information.',
          fileExtension: 'txt',
          size: 430791,
        ),
      )
      ..addFile(
        const TextFile(
          title: 'TeamTrees',
          content:
              'Team Trees, also known as #teamtrees, is a collaborative fundraiser that managed to raise 20 million U.S. dollars before 2020 to plant 20 million trees.',
          fileExtension: 'txt',
          size: 1042,
        ),
      );

    return mediaDirectory;
  }

  void _setSelectedVisitorIndex(int? index) {
    if (index == null) return;

    setState(() => _selectedVisitorIndex = index);
  }

  void _showFilesDialog() {
    final selectedVisitor = visitorsList[_selectedVisitorIndex];
    final filesText = _rootDirectory.accept(selectedVisitor);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FilesDialog(filesText: filesText),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: Column(
          children: [
            FilesVisitorSelection(
              visitorsList: visitorsList,
              selectedIndex: _selectedVisitorIndex,
              onChanged: _setSelectedVisitorIndex,
            ),
            PlatformButton(
              materialColor: Colors.black,
              materialTextColor: Colors.white,
              onPressed: _showFilesDialog,
              text: 'Export files',
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            _rootDirectory.render(context),
          ],
        ),
      ),
    );
  }
}
```
