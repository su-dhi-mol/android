import 'package:active_matrimonial_flutter_app/components/common_app_bar.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (store) => store.state,
      builder: (_, state) {
        final aboutPage = state.staticPageState?.staticPageList?.firstWhere(
              (p) => p.slug?.toLowerCase().contains('about') ?? false,
          orElse: () => null,
        );

        return Scaffold(
          appBar: CommonAppBar(text: "About Us").build(context),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: aboutPage != null
                ? Text(
              aboutPage.details ?? '',
              style: const TextStyle(fontSize: 14, height: 1.6),
            )
                : const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text(
                  'No information available.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}