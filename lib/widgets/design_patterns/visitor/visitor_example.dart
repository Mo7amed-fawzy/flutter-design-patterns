import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../design_patterns/visitor/visitor.dart';
import '../../../themes.dart';
import '../../platform_specific/platform_button.dart';
import 'files_dialog.dart';
import 'files_visitor_selection.dart';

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
    final musicDirectory = Directory(title: 'موسيقى', level: 1)
      ..addFile(
        const AudioFile(
          title: 'Darude - Sandstorm',
          albumTitle: 'Before the Storm',
          fileExtension: 'mp3',
          size: 2612453,
        ),
      )
      ..addFile(const AudioFile(title: 'Toto - Africa', albumTitle: 'Toto IV', fileExtension: 'mp3', size: 3219811))
      ..addFile(
        const AudioFile(
          title: 'Bag Raiders - Shooting Stars',
          albumTitle: 'Bag Raiders',
          fileExtension: 'mp3',
          size: 3811214,
        ),
      );

    final moviesDirectory = Directory(title: 'أفلام', level: 1)
      ..addFile(
        const VideoFile(title: 'The Matrix', directedBy: 'The Wachowskis', fileExtension: 'avi', size: 951495532),
      )
      ..addFile(
        const VideoFile(title: 'Pulp Fiction', directedBy: 'Quentin Tarantino', fileExtension: 'mp4', size: 1251495532),
      );

    final catPicturesDirectory = Directory(title: 'قطط', level: 2)
      ..addFile(const ImageFile(title: 'قط 1', resolution: '640x480px', fileExtension: 'jpg', size: 844497))
      ..addFile(const ImageFile(title: 'قط 2', resolution: '1280x720px', fileExtension: 'jpg', size: 975363))
      ..addFile(const ImageFile(title: 'قط 3', resolution: '1920x1080px', fileExtension: 'png', size: 1975363));

    final picturesDirectory = Directory(title: 'صور', level: 1)
      ..addFile(catPicturesDirectory)
      ..addFile(const ImageFile(title: 'مش قط', resolution: '2560x1440px', fileExtension: 'png', size: 2971361));

    final mediaDirectory = Directory(title: 'وسائط', level: 0, isInitiallyExpanded: true)
      ..addFile(musicDirectory)
      ..addFile(moviesDirectory)
      ..addFile(picturesDirectory)
      ..addFile(Directory(title: 'مجلد جديد', level: 1))
      ..addFile(
        const TextFile(
          title: 'مفيش حاجة غريبة هنا',
          content: 'ده ملف نصي عادي من غير أي معلومات حساسة.',
          fileExtension: 'txt',
          size: 430791,
        ),
      )
      ..addFile(
        const TextFile(
          title: 'TeamTrees',
          content:
              'Team Trees، المعروف كمان بـ #teamtrees، كان حملة تبرعات جماعية جمعت 20 مليون دولار أمريكي قبل سنة 2020 عشان تزرع 20 مليون شجرة.',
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
        padding: const EdgeInsets.symmetric(horizontal: LayoutConstants.paddingL),
        child: Column(
          children: [
            FilesVisitorSelection(
              visitorsList: visitorsList,
              selectedIndex: _selectedVisitorIndex,
              onChanged: _setSelectedVisitorIndex,
            ),
            PlatformButton(
              materialColor: appPrimary,
              materialTextColor: Colors.white,
              onPressed: _showFilesDialog,
              text: 'صدّر الملفات',
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            _rootDirectory.render(context),
          ],
        ),
      ),
    );
  }
}
