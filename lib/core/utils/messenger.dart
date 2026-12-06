import 'package:flutter/material.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showSnack(String message) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
