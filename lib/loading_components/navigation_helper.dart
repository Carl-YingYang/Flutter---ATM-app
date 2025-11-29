import 'package:first_app/loading_components/loadingScreen_pages.dart';
import 'package:flutter/material.dart';

void showLoadingThenNavigate(BuildContext context, Widget nextPage) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const LoadingScreen(),
  );

  await Future.delayed(Duration(seconds: 2));

  Navigator.pop(context); // remove loading
  Navigator.push(context, MaterialPageRoute(builder: (context) => nextPage));
}
