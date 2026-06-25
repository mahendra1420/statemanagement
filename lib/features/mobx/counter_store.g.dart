// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$CounterStore on _CounterStore, Store {
  Computed<bool>? _$isZeroComputed;

  @override
  bool get isZero => (_$isZeroComputed ??=
          Computed<bool>(() => super.isZero, name: '_CounterStore.isZero'))
      .value;
  Computed<bool>? _$isPositiveComputed;

  @override
  bool get isPositive =>
      (_$isPositiveComputed ??= Computed<bool>(() => super.isPositive,
              name: '_CounterStore.isPositive'))
          .value;

  late final _$countAtom = Atom(name: '_CounterStore.count', context: context);

  @override
  int get count {
    _$countAtom.reportRead();
    return super.count;
  }

  @override
  set count(int value) {
    _$countAtom.reportWrite(value, super.count, () {
      super.count = value;
    });
  }

  late final _$lastActionAtom =
      Atom(name: '_CounterStore.lastAction', context: context);

  @override
  String get lastAction {
    _$lastActionAtom.reportRead();
    return super.lastAction;
  }

  @override
  set lastAction(String value) {
    _$lastActionAtom.reportWrite(value, super.lastAction, () {
      super.lastAction = value;
    });
  }

  late final _$_CounterStoreActionController =
      ActionController(name: '_CounterStore', context: context);

  @override
  void increment({int step = 1}) {
    final _$actionInfo = _$_CounterStoreActionController.startAction(
        name: '_CounterStore.increment');
    try {
      return super.increment(step: step);
    } finally {
      _$_CounterStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void decrement({int step = 1}) {
    final _$actionInfo = _$_CounterStoreActionController.startAction(
        name: '_CounterStore.decrement');
    try {
      return super.decrement(step: step);
    } finally {
      _$_CounterStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$_CounterStoreActionController.startAction(
        name: '_CounterStore.reset');
    try {
      return super.reset();
    } finally {
      _$_CounterStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
count: ${count},
lastAction: ${lastAction},
isZero: ${isZero},
isPositive: ${isPositive}
    ''';
  }
}
