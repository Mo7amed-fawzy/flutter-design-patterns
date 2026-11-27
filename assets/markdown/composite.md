## مخطط الكلاس

![مخطط كلاس نمط المركّب](resource:assets/images/composite/composite.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح إزاي اتطبّق نمط **المركّب**.

![مخطط كلاس تنفيذ المركّب](resource:assets/images/composite/composite_implementation.png)

`IFile` بيعرّف واجهة مشتركة لكلاسَي `File` (الورقة) و`Directory` (المركّب):

- `getSize()` - بيرجّع حجم الملف;
- `render()` - بيرسم واجهة المكوّن.

كلاس `File` بينفّذ دالتَي `getSize()` و`render()`، وكمان فيه خصائص `title` و`size` و`icon`. و`Directory` بينفّذ نفس الدوال المطلوبة، بس كمان فيه `title` و`isInitiallyExpanded` وليستة `files` اللي فيها كائنات `IFile`، وبيعرّف دالة `addFile()` اللي بتمكّنك من إضافة كائنات `IFile` للديركتوري (ليستة `files`). والكلاسات `AudioFile` و`ImageFile` و`TextFile` و`VideoFile` بتمدّد كلاس `File` عشان يحدّدوا نوع ملف محدد.

### IFile

واجهة بعرّف دوال لازم مكوّنات الورقة والمركّب تنفّذها.

```dart
abstract interface class IFile {
  int getSize();
  Widget render(BuildContext context);
}
```

### File

تنفيذ ملموس للواجهة `IFile` بيطابق كلاس الورقة في نمط المركّب. في كلاس `File`، دالة `getSize()` بترجّع حجم الملف ببساطة، و`render()` بترجّع ويدجت الملف اللي بيُستخدم في شاشة المثال.

```dart
base class File extends StatelessWidget implements IFile {
  final String title;
  final int size;
  final IconData icon;

  const File({
    required this.title,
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
          title,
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

### الكلاسات الملموسة الموروثة من File

كلهم بيمدّدوا كلاس `File` ويحدّدوا نوع الملف بأيقونة مميزة لكل نوع.

```dart
final class AudioFile extends File {
  const AudioFile({
    required super.title,
    required super.size,
  }) : super(icon: Icons.music_note);
}

final class ImageFile extends File {
  const ImageFile({
    required super.title,
    required super.size,
  }) : super(icon: Icons.image);
}

final class TextFile extends File {
  const TextFile({
    required super.title,
    required super.size,
  }) : super(icon: Icons.description);
}

final class VideoFile extends File {
  const VideoFile({
    required super.title,
    required super.size,
  }) : super(icon: Icons.movie);
}
```

### Directory

تنفيذ ملموس للواجهة `IFile` بيطابق كلاس المركّب في نمط المركّب. زي كلاس `File` بالظبط، دالة `render()` بترجّع ويدجت الديركتوري اللي بيُستخدم في شاشة المثال. بس هنا دالة `getSize()` بتحسب حجم الديركتوري باستدعاء دالة `getSize()` لكل عنصر في ليستة `files` وجمع النتائج. دي الفكرة الأساسية في نمط المركّب: الكلاس المركّب يتعامل مع كل العناصر في الليستة بنفس الطريقة طول ما كلهم بينفّذوا نفس الواجهة.

```dart
class Directory extends StatelessWidget implements IFile {
  final String title;
  final bool isInitiallyExpanded;

  final List<IFile> files = [];

  Directory(this.title, {this.isInitiallyExpanded = false});

  void addFile(IFile file) => files.add(file);

  @override
  int getSize() {
    var sum = 0;

    for (final file in files) {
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
          children: files.map((IFile file) => file.render(context)).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => render(context);
}
```

### المثال

ويدجت `CompositeExample` فيه دالة `buildMediaDirectory()` اللي بتبني هيكل الملفات للمثال. الدالة دي بتوضّح نمط المركّب — رغم إن المكوّنات أنواعها مختلفة، تتعامل معاها بنفس الشكل لأن الواجهة `IFile` واحدة لكل المكوّنات. وده بيخلّينا نحط كائنات `Directory` جوه ديركتوري تاني ونخلطهم مع كائنات `File` الملموسة، فنبني شجرة من مكوّنات `IFile`.

```dart
class CompositeExample extends StatelessWidget {
  const CompositeExample();

  Widget _buildMediaDirectory() {
    final musicDirectory = Directory('Music')
      ..addFile(const AudioFile(title: 'Darude - Sandstorm.mp3', size: 2612453))
      ..addFile(const AudioFile(title: 'Toto - Africa.mp3', size: 3219811))
      ..addFile(
        const AudioFile(
          title: 'Bag Raiders - Shooting Stars.mp3',
          size: 3811214,
        ),
      );

    final moviesDirectory = Directory('Movies')
      ..addFile(const VideoFile(title: 'The Matrix.avi', size: 951495532))
      ..addFile(
        const VideoFile(title: 'The Matrix Reloaded.mp4', size: 1251495532),
      );

    final catPicturesDirectory = Directory('Cats')
      ..addFile(const ImageFile(title: 'Cat 1.jpg', size: 844497))
      ..addFile(const ImageFile(title: 'Cat 2.jpg', size: 975363))
      ..addFile(const ImageFile(title: 'Cat 3.png', size: 1975363));

    final picturesDirectory = Directory('Pictures')
      ..addFile(catPicturesDirectory)
      ..addFile(const ImageFile(title: 'Not a cat.png', size: 2971361));

    final mediaDirectory = Directory('Media', isInitiallyExpanded: true)
      ..addFile(musicDirectory)
      ..addFile(musicDirectory)
      ..addFile(moviesDirectory)
      ..addFile(picturesDirectory)
      ..addFile(Directory('New Folder'))
      ..addFile(
        const TextFile(title: 'Nothing suspicious there.txt', size: 430791),
      )
      ..addFile(const TextFile(title: 'TeamTrees.txt', size: 104));

    return mediaDirectory;
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const ScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: LayoutConstants.paddingL,
        ),
        child: _buildMediaDirectory(),
      ),
    );
  }
}
```
