import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_utils/extensions/extensions.dart';
import 'package:flutter_utils/flutter_utils.dart';
import 'package:flutter_utils/util/util.dart';
import 'package:flutter_utils/widgets/widgets.dart';

const _red = Color(0xFFDA0D1B);
const _yellow = Color(0xFFFFD84D);

void main() {
  Future<void> show(WidgetTester t, Widget child,
      {Color primary = _red, double letters = 1}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp.router(
      theme: ThemeData(
        primaryColor: primary,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(titleTextStyle: TextStyle(fontSize: 25)),
      ),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: letters, maxScaleFactor: letters, child: child!),
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => Scaffold(body: child))
      ]),
    ));
    await t.pump();
  }

  Color? lettersOf(WidgetTester t) =>
      t.widget<Text>(find.text('Give')).style?.color;
  Color? iconOf(WidgetTester t) => t.widget<Icon>(find.byType(Icon)).color;
  ButtonStyle styleOf(WidgetTester t) =>
      t.widget<ButtonStyleButton>(find.bySubtype<ButtonStyleButton>()).style!;

  group('colours', () {
    test('letters are white for as long as they can be read', () {
      expect(_red.readableLetters, Colors.white);
      // Material's own red, on which black would read a little better.
      expect(Colors.red.readableLetters, Colors.white);
      for (final pale in [_yellow, Colors.white, Colors.amber, Colors.lime]) {
        expect(pale.readableLetters.contrastWith(pale), greaterThan(4.5));
      }
    });

    test('a colour stays as it is where it can be read, and is moved where not',
        () {
      expect(_red.readableOn(Colors.white), _red);
      const night = Color(0xFF212332);
      for (final (colour, page) in [
        (_yellow, Colors.white),
        (Colors.white, Colors.white),
        (const Color(0xFF0B1026), night),
        (Colors.black, night),
      ]) {
        expect(colour.readableOn(page).contrastWith(page), greaterThan(4.4),
            reason: '$colour on $page');
      }
    });
  });

  group('the button', () {
    testWidgets('looks as it did on a colour that white can be read on',
        (t) async {
      await show(
          t, CustomTextButton(onTap: () {}, label: 'Give', icon: Icons.add));
      expect((lettersOf(t), iconOf(t)), (Colors.white, Colors.white));
      expect(styleOf(t).backgroundColor!.resolve({}), _red);
      await show(
          t,
          CustomTextButton.secondary(
              onTap: () {}, label: 'Give', icon: Icons.add));
      expect((lettersOf(t), iconOf(t)), (_red, _red));
      expect(styleOf(t).side!.resolve({}),
          const BorderSide(color: _red, width: 1.5));
      await show(t, CustomTextButton.tertiary(onTap: () {}, label: 'Give'));
      expect(lettersOf(t), Colors.white);
      expect(styleOf(t).backgroundColor!.resolve({}), Colors.grey.shade600);
    });

    testWidgets('can be read in a church with a pale colour', (t) async {
      await show(
          t, CustomTextButton(onTap: () {}, label: 'Give', icon: Icons.add),
          primary: _yellow);
      expect(lettersOf(t)!.contrastWith(_yellow), greaterThan(4.5));
      expect(iconOf(t), lettersOf(t));
      await show(
          t,
          CustomTextButton.secondary(
              onTap: () {}, label: 'Give', icon: Icons.add),
          primary: _yellow);
      expect(lettersOf(t)!.contrastWith(Colors.white), greaterThan(4.4));
      expect(iconOf(t), lettersOf(t));
      expect(styleOf(t).side!.resolve({})!.color, lettersOf(t));
    });

    testWidgets('leaves a colour that the page chose alone', (t) async {
      await show(
          t, CustomTextButton(onTap: () {}, label: 'Give', color: Colors.grey));
      expect(lettersOf(t), Colors.white);
      await show(
          t,
          CustomTextButton.secondary(
              onTap: () {}, label: 'Give', color: Colors.grey));
      expect(lettersOf(t), Colors.grey);
      await show(t,
          CustomTextButton(onTap: () {}, label: 'Give', color: Colors.white));
      expect(lettersOf(t), Colors.black);
    });

    testWidgets('says that it is one, and whether it can be pressed',
        (t) async {
      final semantics = t.ensureSemantics();
      await show(t, CustomTextButton(onTap: () {}, label: 'Give'));
      expect(
          t.getSemantics(find.text('Give')),
          isSemantics(
              label: 'Give',
              isButton: true,
              isEnabled: true,
              hasTapAction: true));
      await show(t, const CustomTextButton(onTap: null, label: 'Give'));
      expect(
          t.getSemantics(find.text('Give')),
          isSemantics(
              label: 'Give',
              isButton: true,
              hasEnabledState: true,
              isEnabled: false));
      expect(t.widget<Opacity>(find.byType(Opacity)).opacity, 0.6);
      semantics.dispose();
    });

    testWidgets('spins in the place of its icon', (t) async {
      await show(
          t,
          CustomTextButton(
              onTap: () {}, label: 'Give', icon: Icons.add, isLoading: true));
      expect(find.byType(Icon), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await show(
          t, CustomTextButton(onTap: () {}, label: 'Give', isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('the modal', () {
    Future<void> open(WidgetTester t, String words,
        {bool fitsContent = true, double letters = 1}) async {
      await show(
          t,
          Builder(
              builder: (context) => TextButton(
                  onPressed: () => context.showCustomModal(
                      title: 'Sunday',
                      fitsContent: fitsContent,
                      bottomButton: CustomTextButton(onTap: () {}, label: 'OK'),
                      child: Text(words)),
                  child: const Text('open'))),
          letters: letters);
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    testWidgets('is as high as its words', (t) async {
      await open(t, 'We begin at nine.');
      expect(t.getSize(find.byType(CustomModal)).height, lessThan(250));
      final semantics = t.ensureSemantics();
      expect(t.getSemantics(find.bySemanticsLabel('Close')),
          isSemantics(label: 'Close', isButton: true));
      await t.tap(find.bySemanticsLabel('Close'));
      await t.pumpAndSettle();
      expect(find.byType(CustomModal), findsNothing);
      semantics.dispose();
    });

    testWidgets('and with many words scrolls under its button', (t) async {
      await open(t, 'We begin at nine. ' * 200, letters: 2);
      expect(t.getSize(find.byType(CustomModal)).height, closeTo(844 * .85, 1));
      expect(find.text('OK').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('stays as high as it was where nothing else is asked',
        (t) async {
      await open(t, 'We begin at nine.', fitsContent: false);
      expect(t.getSize(find.byType(CustomModal)).height, closeTo(844 * .85, 1));
    });
  });

  testWidgets('the question can be closed beside it only where that was asked',
      (t) async {
    for (final can in [false, true]) {
      Object? answer = 'none';
      await show(
          t,
          Builder(
              builder: (context) => TextButton(
                  onPressed: () async => answer =
                      await context.showDialogWithBooleanResult(
                          title: 'Sure?', message: '', barrierDismissible: can),
                  child: const Text('open'))));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(200, 20));
      await t.pumpAndSettle();
      expect(find.text('Sure?'), can ? findsNothing : findsOneWidget);
      expect(answer, can ? null : 'none');
      if (!can) await t.tap(find.text('NO'));
      await t.pumpAndSettle();
    }
  });

  testWidgets('its words scroll when they do not fit, and its buttons stay',
      (t) async {
    await show(
        t,
        Builder(
            builder: (context) => TextButton(
                onPressed: () => context.showDialogWithBooleanResult(
                    title: 'Sure?', message: '${'It is long. ' * 200}The end.'),
                child: const Text('open'))),
        letters: 2);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final words = find.textContaining('The end.');
    expect(t.getRect(words).bottom, greaterThan(844));
    expect(t.getRect(find.text('YES')).bottom, lessThan(844));
    await t.drag(find.text('Sure?'), const Offset(0, -20000));
    await t.pumpAndSettle();
    expect(t.getRect(words).bottom, lessThan(t.getRect(find.text('YES')).top));
    await t.tap(find.text('YES'));
    await t.pumpAndSettle();
    expect(words, findsNothing);
  });

  testWidgets('its "no" can be read in the dark too', (t) async {
    for (final dark in [false, true]) {
      await t.pumpWidget(MaterialApp(
        key: ValueKey(dark),
        theme: dark
            ? ThemeData.dark().copyWith(
                appBarTheme: const AppBarTheme(titleTextStyle: TextStyle()))
            : ThemeData(
                appBarTheme: const AppBarTheme(titleTextStyle: TextStyle())),
        home: Builder(
            builder: (context) => TextButton(
                onPressed: () => context.showDialogWithBooleanResult(
                    title: 'Sure?', message: ''),
                child: const Text('open'))),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      final page = Theme.of(t.element(find.text('NO'))).colorScheme.surface;
      expect(t.widget<Text>(find.text('NO')).style!.color!.contrastWith(page),
          greaterThan(4.5));
    }
  });

  testWidgets('the end of a list that failed is a button, and fits large words',
      (t) async {
    loadingWidget30 = const SizedBox();
    final semantics = t.ensureSemantics();
    for (final (status, words) in [
      (LoadStatus.error, 'An error occurred, try again'),
      (LoadStatus.noInternet, 'Internet Connection Lost, Retry'),
    ]) {
      var asked = 0;
      await show(
          t,
          LoadMore(
              status: status,
              initialStatus: LoadStatus.initialLoadSuccess,
              onLoadMore: () => asked++,
              child: const CustomScrollView(slivers: [])),
          letters: 2);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(t.getSemantics(find.text(words)),
          isSemantics(label: words, isButton: true, hasTapAction: true));
      await t.tap(find.text(words));
      expect(asked, 1);
    }
    semantics.dispose();
  });

  testWidgets('that there are no more fits large words', (t) async {
    await show(
        t,
        LoadMore(
            status: LoadStatus.completed,
            initialStatus: LoadStatus.initialLoadSuccess,
            onLoadMore: () {},
            child: const CustomScrollView(slivers: [])),
        letters: 2);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text(' No more items '), findsOneWidget);
  });

  testWidgets('a tab is heard once, tapped or slid to, and can be opened',
      (t) async {
    final heard = <int>[];
    final open = ValueNotifier(0);
    await show(
        t,
        DefaultTabController(
          length: 2,
          child: ValueListenableBuilder(
            valueListenable: open,
            builder: (_, tab, child) => TabListener(
              open: tab,
              onOpened: (tab) {
                heard.add(tab);
                open.value = tab;
              },
              child: child!,
            ),
            child: const Column(children: [
              TabBar(tabs: [Tab(text: 'Mine'), Tab(text: 'Church')]),
              Expanded(child: TabBarView(children: [Text('a'), Text('b')])),
            ]),
          ),
        ));
    expect(heard, isEmpty);
    await t.tap(find.text('Church'));
    await t.pumpAndSettle();
    expect(heard, [1]);
    await t.fling(find.byType(TabBarView), const Offset(300, 0), 1000);
    await t.pumpAndSettle();
    expect(heard, [1, 0]);
    open.value = 1;
    await t.pumpAndSettle();
    expect(find.text('b'), findsOneWidget);
    // Whoever opened it knows.
    expect(heard, [1, 0]);
  });
}
