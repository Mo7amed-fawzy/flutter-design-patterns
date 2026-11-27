## مخطط الكلاس

![مخطط كلاس واجهة مجمّعة](resource:assets/images/facade/facade.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **واجهة مجمّعة**.

![مخطط تنفيذ كلاس واجهة مجمّعة](resource:assets/images/facade/facade_implementation.png)

فيه كذا API عشان نتواصل مع الأجهزة الذكية (نشغّلها ونطفّيها): `AudioApi`، `CameraApi`، `PlaystationApi`، `SmartHomeApi` و`TvApi`. و`NetflixApi` بيوفّر دوالات عشان نتصل بمنصة نتفليكس، نفصل منها، ونشغّل الفيلم المختار.

الـ APIs بيستخدموها كلاسات الواجهة المجمّعة:

- `GamingFacade` - بيستخدم `PlaystationApi` و`CameraApi` وبيوفّر دوالات متعلقة بالألعاب والبث؛
- `SmartHomeFacade` - بيستخدم `AudioApi`، `CameraApi`، `SmartHomeApi`، `TvApi` و`NetflixApi`. وبيوفّر دوالات للألعاب والبث (`GamingFacade` اتستخدم تاني مع تواصل إضافي مع الأجهزة الذكية التانية) ودوالات متعلقة بتشغيل فيلم من منصة نتفليكس.

الواجهتين الاتنين بيستخدموا كلاس `SmartHomeState` عشان يحفظوا الحالة الحالية للأجهزة الذكية.

ويدجت `FacadeExample` بيحتوي على `SmartHomeFacade` عشان يتواصل مع الأجهزة الذكية بالدوالات اللي الواجهة بتوفّرها.

### الـ APIs

- `AudioApi` - API لتشغيل وإطفاء السماعات الذكية.

```dart
class AudioApi {
  const AudioApi();

  bool turnSpeakersOn() => true;

  bool turnSpeakersOff() => false;
}
```

- `CameraApi` - API لتشغيل وإطفاء كاميرا البث.

```dart
class CameraApi {
  const CameraApi();

  bool turnCameraOn() => true;

  bool turnCameraOff() => false;
}
```

- `NetflixApi` - API عشان نتصل بمنصة نتفليكس، نفصل منها، ونشغّل الفيلم.

```dart
class NetflixApi {
  const NetflixApi();

  bool connect() => true;

  bool disconnect() => false;

  void play(String title) {
    // ignore: avoid_print
    print("'$title' has started started playing on Netflix.");
  }
}
```

- `PlaystationApi` - API لتشغيل وإطفاء جهاز الألعاب (PlayStation).

```dart
class PlaystationApi {
  const PlaystationApi();

  bool turnOn() => true;

  bool turnOff() => false;
}
```

- `SmartHomeApi` - API لتشغيل وإطفاء الإضاءة الذكية.

```dart
class SmartHomeApi {
  const SmartHomeApi();

  bool turnLightsOn() => true;

  bool turnLightsOff() => false;
}
```

- `TvApi` - API لتشغيل وإطفاء التلفزيون الذكي.

```dart
class TvApi {
  const TvApi();

  bool turnOn() => true;

  bool turnOff() => false;
}
```

### SmartHomeState

كلاس بيخزّن الحالة الحالية لكل الأجهزة الذكية في البيت.

```dart
class SmartHomeState {
  bool tvOn = false;
  bool audioSystemOn = false;
  bool netflixConnected = false;
  bool gamingConsoleOn = false;
  bool streamingCameraOn = false;
  bool lightsOn = true;
}
```

### GamingFacade

كلاس واجهة مجمّعة بيستخدم APIs بتاعة PlayStation وكاميرا البث وبيوفّر دوالات مبسّطة لاستخدامهم:

- `startGaming()` - بيستخدم `PlaystationApi` عشان يشغّل جهاز الألعاب؛
- `stopGaming()` - بيستخدم `PlaystationApi` عشان يطفّي جهاز الألعاب؛
- `startStreaming()` - بيستخدم `CameraApi` عشان يشغّل كاميرا البث وبيستدعي ميثود `startGaming`؛
- `stopStreaming()` - بيستخدم `CameraApi` عشان يطفّي كاميرا البث وبيستدعي ميثود `stopGaming`.

```dart
class GamingFacade {
  const GamingFacade({
    this.playstationApi = const PlaystationApi(),
    this.cameraApi = const CameraApi(),
  });

  final PlaystationApi playstationApi;
  final CameraApi cameraApi;

  void startGaming(SmartHomeState smartHomeState) {
    smartHomeState.gamingConsoleOn = playstationApi.turnOn();
  }

  void stopGaming(SmartHomeState smartHomeState) {
    smartHomeState.gamingConsoleOn = playstationApi.turnOff();
  }

  void startStreaming(SmartHomeState smartHomeState) {
    smartHomeState.streamingCameraOn = cameraApi.turnCameraOn();
    startGaming(smartHomeState);
  }

  void stopStreaming(SmartHomeState smartHomeState) {
    smartHomeState.streamingCameraOn = cameraApi.turnCameraOff();
    stopGaming(smartHomeState);
  }
}
```

### SmartHomeFacade

كلاس واجهة مجمّعة بيستخدم APIs بتاعة التلفزيون الذكي والأجهزة الصوتية ومنصة نتفليكس ومعدات البيت الذكي. كمان بيستخدم `GamingFacade`. وفيه كذا ميثود عشان تبسّط أفعال البيت الذكي:

- `startMovie()` - بيستخدم كذا API مختلف عشان يطفّي النور، يشغّل التلفزيون والسماعات، يتصل بمنصة نتفليكس، ويبدأ تشغيل الفيلم المختار؛
- `stopMovie()` - بيستخدم كذا API مختلف عشان يفصل من نتفليكس، يطفّي التلفزيون والسماعات، ويرجّع النور شغّال؛
- `startGaming()` - بيستخدم `SmartHomeApi` عشان يطفّي النور، يشغّل التلفزيون عن طريق `TvApi`، وبيستدعي `GamingFacade` عشان يبدأ جلسة الألعاب؛
- `stopGaming()` - بيستخدم `GamingFacade` عشان يوقف جلسة الألعاب، يطفّي التلفزيون بـ`TvApi`، ويرجّع النور شغّال بـ`SmartHomeApi`؛
- `startStreaming()` - بيستخدم `SmartHomeApi` عشان يشغّل النور، يشغّل التلفزيون عن طريق `TvApi`، وبيستدعي `GamingFacade` عشان يبدأ جلسة البث؛
- `stopStreaming()` - بيستخدم `GamingFacade` عشان يوقف جلسة البث، يطفّي التلفزيون بـ`TvApi`، ويرجّع النور شغّال بـ`SmartHomeApi`.

```dart
class SmartHomeFacade {
  const SmartHomeFacade({
    this.gamingFacade = const GamingFacade(),
    this.tvApi = const TvApi(),
    this.audioApi = const AudioApi(),
    this.netflixApi = const NetflixApi(),
    this.smartHomeApi = const SmartHomeApi(),
  });

  final GamingFacade gamingFacade;
  final TvApi tvApi;
  final AudioApi audioApi;
  final NetflixApi netflixApi;
  final SmartHomeApi smartHomeApi;

  void startMovie(SmartHomeState smartHomeState, String movieTitle) {
    smartHomeState.lightsOn = smartHomeApi.turnLightsOff();
    smartHomeState.tvOn = tvApi.turnOn();
    smartHomeState.audioSystemOn = audioApi.turnSpeakersOn();
    smartHomeState.netflixConnected = netflixApi.connect();
    netflixApi.play(movieTitle);
  }

  void stopMovie(SmartHomeState smartHomeState) {
    smartHomeState.netflixConnected = netflixApi.disconnect();
    smartHomeState.tvOn = tvApi.turnOff();
    smartHomeState.audioSystemOn = audioApi.turnSpeakersOff();
    smartHomeState.lightsOn = smartHomeApi.turnLightsOn();
  }

  void startGaming(SmartHomeState smartHomeState) {
    smartHomeState.lightsOn = smartHomeApi.turnLightsOff();
    smartHomeState.tvOn = tvApi.turnOn();
    gamingFacade.startGaming(smartHomeState);
  }

  void stopGaming(SmartHomeState smartHomeState) {
    gamingFacade.stopGaming(smartHomeState);
    smartHomeState.tvOn = tvApi.turnOff();
    smartHomeState.lightsOn = smartHomeApi.turnLightsOn();
  }

  void startStreaming(SmartHomeState smartHomeState) {
    smartHomeState.lightsOn = smartHomeApi.turnLightsOn();
    smartHomeState.tvOn = tvApi.turnOn();
    gamingFacade.startStreaming(smartHomeState);
  }

  void stopStreaming(SmartHomeState smartHomeState) {
    gamingFacade.stopStreaming(smartHomeState);
    smartHomeState.tvOn = tvApi.turnOff();
    smartHomeState.lightsOn = smartHomeApi.turnLightsOn();
  }
}
```

### مثال

ويدجت `FacadeExample` بيحتوي على `SmartHomeState` اللي بيخزّن الحالة الحالية للأجهزة الذكية و`SmartHomeFacade` عشان يبسّط "الأفعال الذكية". الويدجت ده بيعرف بس الدوالات المبسّطة اللي واجهة البيت الذكي بتقدّمها، ومش مهمّه تفاصيل تنفيذها أو التبعيات بين الكلاسات أو الواجهات التانية أو عدد الـ APIs المختلفة اللي بتنفّذ فعل واحد. ده بيخلّينا ننفّذ منطق معقّد للتعامل مع أفعال البيت الذكي بمجرّد إننا نفتح أو نغلق المفتاح في ويدجتات `ModeSwitcher`. كمان تفاصيل تنفيذ دوالات التعامل مع الأجهزة الذكية في `SmartHomeFacade` ممكن تتغيّر أو تتحسّن من غير ما تؤثّر على كود الـ UI.

```dart
class FacadeExample extends StatefulWidget {
  const FacadeExample();

  @override
  _FacadeExampleState createState() => _FacadeExampleState();
}

class _FacadeExampleState extends State<FacadeExample> {
  final _smartHomeFacade = const SmartHomeFacade();
  final _smartHomeState = SmartHomeState();

  var _homeCinemaModeOn = false;
  var _gamingModeOn = false;
  var _streamingModeOn = false;

  bool get _isAnyModeOn =>
      _homeCinemaModeOn || _gamingModeOn || _streamingModeOn;

  void _changeHomeCinemaMode(bool activated) {
    if (activated) {
      _smartHomeFacade.startMovie(_smartHomeState, 'Movie title');
    } else {
      _smartHomeFacade.stopMovie(_smartHomeState);
    }

    setState(() => _homeCinemaModeOn = activated);
  }

  void _changeGamingMode(bool activated) {
    if (activated) {
      _smartHomeFacade.startGaming(_smartHomeState);
    } else {
      _smartHomeFacade.stopGaming(_smartHomeState);
    }

    setState(() => _gamingModeOn = activated);
  }

  void _changeStreamingMode(bool activated) {
    if (activated) {
      _smartHomeFacade.startStreaming(_smartHomeState);
    } else {
      _smartHomeFacade.stopStreaming(_smartHomeState);
    }

    setState(() => _streamingModeOn = activated);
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
          children: <Widget>[
            ModeSwitcher(
              title: 'Home cinema mode',
              activated: _homeCinemaModeOn,
              onChanged: !_isAnyModeOn || _homeCinemaModeOn
                  ? _changeHomeCinemaMode
                  : null,
            ),
            ModeSwitcher(
              title: 'Gaming mode',
              activated: _gamingModeOn,
              onChanged:
                  !_isAnyModeOn || _gamingModeOn ? _changeGamingMode : null,
            ),
            ModeSwitcher(
              title: 'Streaming mode',
              activated: _streamingModeOn,
              onChanged: !_isAnyModeOn || _streamingModeOn
                  ? _changeStreamingMode
                  : null,
            ),
            const SizedBox(height: LayoutConstants.spaceXL * 2),
            Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    DeviceIcon(
                      iconData: FontAwesomeIcons.tv,
                      activated: _smartHomeState.tvOn,
                    ),
                    DeviceIcon(
                      iconData: FontAwesomeIcons.film,
                      activated: _smartHomeState.netflixConnected,
                    ),
                    DeviceIcon(
                      iconData: Icons.speaker,
                      activated: _smartHomeState.audioSystemOn,
                    ),
                  ],
                ),
                const SizedBox(height: LayoutConstants.spaceXL),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    DeviceIcon(
                      iconData: FontAwesomeIcons.playstation,
                      activated: _smartHomeState.gamingConsoleOn,
                    ),
                    DeviceIcon(
                      iconData: FontAwesomeIcons.video,
                      activated: _smartHomeState.streamingCameraOn,
                    ),
                    DeviceIcon(
                      iconData: FontAwesomeIcons.lightbulb,
                      activated: _smartHomeState.lightsOn,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```
