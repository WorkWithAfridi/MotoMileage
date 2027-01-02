import 'package:flutter/material.dart';

/// Every secondary page opens the same way.
Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));
