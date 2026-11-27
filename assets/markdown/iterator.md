## مخطط الكلاس

![مخطط كلاس المكرّر](resource:assets/images/iterator/iterator.png)

## التنفيذ

### مخطط الكلاس

مخطط الكلاس اللي تحت بيوضّح تنفيذ نمط التصميم **المكرّر**.

![مخطط تنفيذ كلاس المكرّر](resource:assets/images/iterator/iterator_implementation.png)

`ITreeCollection` بيعرّف واجهة مشتركة لكل مجموعات الشجرة المحددة:

- `createIterator()` - بينشئ مكرّر لمجموعة الشجرة المحددة؛
- `getTitle()` - بيرجّع عنوان مجموعة الشجرة اللي بيستخدم في الـ UI.

`DepthFirstTreeCollection` و`BreadthFirstTreeCollection` تنفيذين ملموسين لواجهة `ITreeCollection`. `DepthFirstTreeCollection` بينشئ `DepthFirstIterator`، أما `BreadthFirstTreeCollection` فبينشئ `BreadthFirstIterator`. وكلهم بيخزّنوا كائن `Graph` عشان يحفظوا بنية بيانات الشجرة نفسها.

`ITreeIterator` بيعرّف واجهة مشتركة لكل المكرّرات المحددة لمجموعة الشجرة:

- `hasNext()` - بيرجّع true لو المكرّر لسه ما وصلش لنهاية المجموعة، وfalse غير كده؛
- `getNext()` - بيرجّع القيمة الجاية من المجموعة؛
- `reset()` - بيعيد المكرّر للأول وبيحط موضعه الحالي في البداية.

`DepthFirstIterator` و`BreadthFirstIterator` تنفيذين ملموسين لواجهة `ITreeIterator`. `DepthFirstIterator` بينفّذ خوارزمية **العمق أولاً** عشان يمشي على مجموعة الشجرة. وبنفس الطريقة `BreadthFirstIterator` بينفّذ خوارزمية **العرض أولاً**. الفرق الأساسي بين الخوارزميتين هو ترتيب زيارة العُقد كلها. فخوارزمية العمق أولاً اتنفّذت باستخدام بنية بيانات **الستاك**، أما خوارزمية العرض أولاً فبتستخدم بنية بيانات **الطابور** عشان تخزّن العُقد (الـ vertices) اللي لازم تتزار بعدين.

`IteratorExample` بيشير للواجهتين - `ITreeCollection` و`ITreeIterator` - عشان يحدد مجموعة الشجرة المطلوبة وينشئ مكرّر مناسب لها.

### Graph

كلاس بيخزّن قائمة التجاور (adjacency list) للجراف. بتتخزّن كخريطة (map): المفتاح بيمثّل id العقدة (vertix) والقيمة هي قائمة بالرؤوس (ids لعُقد تانية) المجاورة للرأس صاحب الـ id ده (المفتاح). وكمان الكلاس بيعرّف ميثود `addEdge()` عشان يضيف حافة لقائمة التجاور.

```dart
class Graph {
  final Map<int, Set<int>> adjacencyList = {};

  void addEdge(int source, int target) => adjacencyList.containsKey(source)
      ? adjacencyList[source]!.add(target)
      : adjacencyList[source] = {target};
}
```

### ITreeCollection

واجهة بعرّف دوالات لازم كل كلاسات مجموعات الشجرة المحددة تنفّذها.

```dart
abstract interface class ITreeCollection {
  ITreeIterator createIterator();
  String getTitle();
}
```

### مجموعات الشجرة

- `DepthFirstTreeCollection` - كلاس مجموعة شجرة بيخزّن كائن الـ graph وينفّذ ميثود `createIterator()` عشان ينشئ مكرّر بيستخدم خوارزمية العمق أولاً عشان يمشي على الجراف.

```dart
class DepthFirstTreeCollection implements ITreeCollection {
  const DepthFirstTreeCollection(this.graph);

  final Graph graph;

  @override
  ITreeIterator createIterator() => DepthFirstIterator(this);

  @override
  String getTitle() => 'Depth-first';
}
```

- `BreadthFirstTreeCollection` - كلاس مجموعة شجرة بيخزّن كائن الـ graph وينفّذ ميثود `createIterator()` عشان ينشئ مكرّر بيستخدم خوارزمية العرض أولاً عشان يمشي على الجراف.

```dart
class BreadthFirstTreeCollection implements ITreeCollection {
  const BreadthFirstTreeCollection(this.graph);

  final Graph graph;

  @override
  ITreeIterator createIterator() => BreadthFirstIterator(this);

  @override
  String getTitle() => 'Breadth-first';
}
```

### ITreeIterator

واجهة بعرّف دوالات لازم كل المكرّرات المحددة لمجموعة الشجرة تنفّذها.

```dart
abstract interface class ITreeIterator {
  bool hasNext();
  int? getNext();
  void reset();
}
```

### مكرّرات الشجرة

- `DepthFirstIterator` - تنفيذ محدد لمكرّر الشجرة بيمشي على مجموعة الشجرة باستخدام خوارزمية العمق أولاً. الخوارزمية دي بتستخدم بنية بيانات **الستاك** عشان تخزّن الرؤوس (العُقد) اللي لازم تتزار بعدين بميثود `getNext()`.

```dart
class DepthFirstIterator implements ITreeIterator {
  final DepthFirstTreeCollection treeCollection;
  final Set<int> visitedNodes = <int>{};
  final ListQueue<int> nodeStack = ListQueue<int>();

  final _initialNode = 1;
  late int _currentNode;

  DepthFirstIterator(this.treeCollection) {
    _currentNode = _initialNode;
    nodeStack.add(_initialNode);
  }

  Map<int, Set<int>> get adjacencyList => treeCollection.graph.adjacencyList;

  @override
  bool hasNext() => nodeStack.isNotEmpty;

  @override
  int? getNext() {
    if (!hasNext()) return null;

    _currentNode = nodeStack.removeLast();
    visitedNodes.add(_currentNode);

    if (adjacencyList.containsKey(_currentNode)) {
      for (final node in adjacencyList[_currentNode]!
          .where((n) => !visitedNodes.contains(n))) {
        nodeStack.addLast(node);
      }
    }

    return _currentNode;
  }

  @override
  void reset() {
    _currentNode = _initialNode;
    visitedNodes.clear();
    nodeStack.clear();
    nodeStack.add(_initialNode);
  }
}
```

- `BreadthFirstIterator` - تنفيذ محدد لمكرّر الشجرة بيمشي على مجموعة الشجرة باستخدام خوارزمية العرض أولاً. الخوارزمية دي بتستخدم بنية بيانات **الطابور** عشان تخزّن الرؤوس (العُقد) اللي لازم تتزار بعدين بميثود `getNext()`.

```dart
class BreadthFirstIterator implements ITreeIterator {
  final BreadthFirstTreeCollection treeCollection;
  final Set<int> visitedNodes = <int>{};
  final ListQueue<int> nodeQueue = ListQueue<int>();

  final _initialNode = 1;
  late int _currentNode;

  BreadthFirstIterator(this.treeCollection) {
    _currentNode = _initialNode;
    nodeQueue.add(_initialNode);
  }

  Map<int, Set<int>> get adjacencyList => treeCollection.graph.adjacencyList;

  @override
  bool hasNext() => nodeQueue.isNotEmpty;

  @override
  int? getNext() {
    if (!hasNext()) return null;

    _currentNode = nodeQueue.removeFirst();
    visitedNodes.add(_currentNode);

    if (adjacencyList.containsKey(_currentNode)) {
      for (final node in adjacencyList[_currentNode]!
          .where((n) => !visitedNodes.contains(n))) {
        nodeQueue.addLast(node);
      }
    }

    return _currentNode;
  }

  @override
  void reset() {
    _currentNode = _initialNode;
    visitedNodes.clear();
    nodeQueue.clear();
    nodeQueue.add(_initialNode);
  }
}
```

### مثال

ويدجت `IteratorExample` مسؤول عن بناء الشجرة (الجراف) باستخدام كلاس `Graph` وفيه قائمة بكائنات مجموعات الشجرة. بعد ما نختار مجموعة الشجرة المحددة من القائمة ونستدعي ميثود `traverseTree()`، مكرّر مناسب للمجموعة دي يتعمل ويستخدم عشان يمشي على بنية بيانات الشجرة.
زي ما تشوف في ميثود `traverseTree()`، كل تفاصيل تنفيذ المشي على مجموعة الشجرة مخفية عن العميل، وبيستخدم بس ميثودي `hasNext()` و`getNext()` المعرّفين في واجهة `ITreeIterator` عشان يمرّ على كل الرؤوس (العُقد) في كائن `Graph` المبني (الشجرة).

```dart
class IteratorExample extends StatefulWidget {
  const IteratorExample();

  @override
  _IteratorExampleState createState() => _IteratorExampleState();
}

class _IteratorExampleState extends State<IteratorExample> {
  final List<ITreeCollection> treeCollections = [];

  var _selectedTreeCollectionIndex = 0;
  int? _currentNodeIndex = 0;
  var _isTraversing = false;

  @override
  void initState() {
    super.initState();

    final graph = _buildGraph();

    treeCollections
      ..add(BreadthFirstTreeCollection(graph))
      ..add(DepthFirstTreeCollection(graph));
  }

  Graph _buildGraph() => Graph()
    ..addEdge(1, 2)
    ..addEdge(1, 3)
    ..addEdge(1, 4)
    ..addEdge(2, 5)
    ..addEdge(3, 6)
    ..addEdge(3, 7)
    ..addEdge(4, 8);

  void _setSelectedTreeCollectionIndex(int? index) {
    if (index == null) return;

    setState(() => _selectedTreeCollectionIndex = index);
  }

  Future<void> _traverseTree() async {
    _toggleIsTraversing();

    final iterator =
        treeCollections[_selectedTreeCollectionIndex].createIterator();

    while (iterator.hasNext()) {
      if (!mounted) return;

      setState(() => _currentNodeIndex = iterator.getNext());

      await Future.delayed(const Duration(seconds: 1));
    }

    _toggleIsTraversing();
  }

  void _toggleIsTraversing() => setState(() => _isTraversing = !_isTraversing);

  void _reset() => setState(() => _currentNodeIndex = 0);

  Color _getBackgroundColor(int index) =>
      _currentNodeIndex == index ? Colors.red[200]! : Colors.white;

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
            TreeCollectionSelection(
              treeCollections: treeCollections,
              selectedIndex: _selectedTreeCollectionIndex,
              onChanged:
                  !_isTraversing ? _setSelectedTreeCollectionIndex : null,
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                PlatformButton(
                  materialColor: Colors.black,
                  materialTextColor: Colors.white,
                  onPressed: _currentNodeIndex == 0 ? _traverseTree : null,
                  text: 'Traverse',
                ),
                PlatformButton(
                  materialColor: Colors.black,
                  materialTextColor: Colors.white,
                  onPressed:
                      _isTraversing || _currentNodeIndex == 0 ? null : _reset,
                  text: 'Reset',
                ),
              ],
            ),
            const SizedBox(height: LayoutConstants.spaceL),
            Box(
              nodeId: 1,
              color: _getBackgroundColor(1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  Box(
                    nodeId: 2,
                    color: _getBackgroundColor(2),
                    child: Box(
                      nodeId: 5,
                      color: _getBackgroundColor(5),
                    ),
                  ),
                  Box(
                    nodeId: 3,
                    color: _getBackgroundColor(3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Box(
                          nodeId: 6,
                          color: _getBackgroundColor(6),
                        ),
                        Box(
                          nodeId: 7,
                          color: _getBackgroundColor(7),
                        ),
                      ],
                    ),
                  ),
                  Box(
                    nodeId: 4,
                    color: _getBackgroundColor(4),
                    child: Box(
                      nodeId: 8,
                      color: _getBackgroundColor(8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```
