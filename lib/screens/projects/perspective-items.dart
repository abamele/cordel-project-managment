import 'dart:ui';

import 'package:flutter/material.dart';

class PerspectiveItems extends StatelessWidget {
  const PerspectiveItems({
    super.key,
    required this.generateItems,
    required this.currentIndex,
    required this.heightItem,
    required this.pagePercent,
    required this.children,
  });

  final int generateItems;
  final int currentIndex;
  final double heightItem;
  final double pagePercent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final height = constraints.maxHeight;

      return Stack(
        fit: StackFit.expand,
        children: [
          // Generate items with proper bounds checking
          ...List.generate(generateItems, (index) {
            final invertedIndex = (generateItems - 2) - index;
            final indexPlus = index; //index + 1;
            final positionPercent = indexPlus / generateItems;
            final endPositionPercent = index / generateItems;

            final childIndex = currentIndex - (invertedIndex + 1);

            // Only render if the index is valid
            if (childIndex >= 0 && childIndex < children.length) {
              return _TransformedItem(
                child: children[childIndex],
                heightItem: heightItem,
                factorChange: pagePercent,
                scale: lerpDouble(.5, 1.1, positionPercent)!,
                endScale: lerpDouble(.5, 1.0, endPositionPercent)!,
                translateY: (height - heightItem) * positionPercent,
                endTranslateY: (height - heightItem) * endPositionPercent,
              );
            } else {
              return const SizedBox();
            }
          }),

          // Hide bottom items with bounds checking
          if (currentIndex < (children.length - 1))
            _TransformedItem(
              child: children[currentIndex + 1],
              heightItem: heightItem,
              factorChange: pagePercent,
              translateY: height + 20,
              endTranslateY: (height - heightItem),
            )
          else
            const SizedBox(),

          // Static Last Item with bounds checking
          if (currentIndex > (generateItems - 1) &&
              (currentIndex - generateItems) >= 0 &&
              (currentIndex - generateItems) < children.length)
            _TransformedItem(
              child: children[currentIndex - generateItems],
              heightItem: heightItem,
              factorChange: 1.0,
              endScale: .5,
            )
          else
            const SizedBox(),
        ],
      );
    });
  }
}

class _TransformedItem extends StatelessWidget {
  const _TransformedItem({
    super.key,
    required this.child,
    required this.heightItem,
    required this.factorChange,
    this.scale = 1.0,
    this.endScale = 1.0,
    this.translateY = 0.0,
    this.endTranslateY = 0.0,
  });

  final Widget child;
  final double heightItem;
  final double factorChange;
  final double scale;
  final double endScale;
  final double translateY;
  final double endTranslateY;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.topCenter,
        transformHitTests: true,
        transform: Matrix4.identity()
        ..scale(lerpDouble(scale, endScale, factorChange),)
        ..translate(
            0.0, lerpDouble(translateY, endTranslateY, factorChange)!, 0.0),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: heightItem,
          width: double.infinity,
          child: child,
        ),
      ),
    );
  }
}
