import 'package:material_ui/material_ui.dart';

class SpringPagePhysics extends PageScrollPhysics {
  const new({super.parent});

  @override
  SpringPagePhysics applyTo(ScrollPhysics? ancestor) =>
      SpringPagePhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => Springs.standardDefaultSpatial;
}
