import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_metrics.dart';

/// Sizes every card to the tallest natural card at the current column width.
/// Measuring the whole grid keeps different rows equal without fixed heights,
/// duplicate hidden widgets, or a frame where the cards have different sizes.
class AppEqualHeightGrid extends MultiChildRenderObjectWidget {
  const AppEqualHeightGrid({
    super.key,
    required this.crossAxisCount,
    this.spacing = AppSpacing.gridGap,
    this.runSpacing = AppSpacing.gridGap,
    super.children,
  }) : assert(crossAxisCount > 0),
       assert(spacing >= 0),
       assert(runSpacing >= 0);

  final int crossAxisCount;
  final double spacing;
  final double runSpacing;

  @override
  RenderObject createRenderObject(BuildContext context) {
    // Text changes can grow a card even when the grid width stays the same.
    MediaQuery.textScalerOf(context);
    return _RenderEqualHeightGrid(
      crossAxisCount: crossAxisCount,
      spacing: spacing,
      runSpacing: runSpacing,
      textDirection: Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    MediaQuery.textScalerOf(context);
    final grid = renderObject as _RenderEqualHeightGrid;
    grid
      ..crossAxisCount = crossAxisCount
      ..spacing = spacing
      ..runSpacing = runSpacing
      ..textDirection = Directionality.of(context)
      ..markNeedsLayout();
  }
}

class _GridParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeightGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GridParentData> {
  _RenderEqualHeightGrid({
    required int crossAxisCount,
    required double spacing,
    required double runSpacing,
    required TextDirection textDirection,
  }) : _crossAxisCount = crossAxisCount,
       _spacing = spacing,
       _runSpacing = runSpacing,
       _textDirection = textDirection;

  int _crossAxisCount;
  set crossAxisCount(int value) {
    if (_crossAxisCount == value) return;
    _crossAxisCount = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _runSpacing;
  set runSpacing(double value) {
    if (_runSpacing == value) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GridParentData) {
      child.parentData = _GridParentData();
    }
  }

  double _cardWidth(double width) =>
      math.max(0, width - _spacing * (_crossAxisCount - 1)) / _crossAxisCount;

  Size _gridSize(BoxConstraints constraints, double height) {
    final rows = (childCount / _crossAxisCount).ceil();
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        rows == 0 ? 0 : rows * height + (rows - 1) * _runSpacing,
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    assert(constraints.hasBoundedWidth, 'Card grids need a bounded width.');
    final naturalConstraints = BoxConstraints.tightFor(
      width: _cardWidth(constraints.maxWidth),
    );
    double height = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      height = math.max(height, child.getDryLayout(naturalConstraints).height);
      child = childAfter(child);
    }
    return _gridSize(constraints, height);
  }

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'Card grids need a bounded width.');
    final width = _cardWidth(constraints.maxWidth);
    final naturalConstraints = BoxConstraints.tightFor(width: width);
    double height = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      child.layout(naturalConstraints, parentUsesSize: true);
      height = math.max(height, child.size.height);
      child = childAfter(child);
    }

    final cardConstraints = BoxConstraints.tight(Size(width, height));
    child = firstChild;
    var index = 0;
    while (child != null) {
      child.layout(cardConstraints, parentUsesSize: true);
      final column = index % _crossAxisCount;
      final visualColumn = _textDirection == TextDirection.ltr
          ? column
          : _crossAxisCount - column - 1;
      (child.parentData! as _GridParentData).offset = Offset(
        visualColumn * (width + _spacing),
        (index ~/ _crossAxisCount) * (height + _runSpacing),
      );
      child = childAfter(child);
      index++;
    }
    size = _gridSize(constraints, height);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
