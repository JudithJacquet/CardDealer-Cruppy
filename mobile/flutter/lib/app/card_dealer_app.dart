import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home/bloc/home_bloc.dart';
import '../features/home/presentation/home_page.dart';
import '../features/home/repository/home_repository.dart';
import 'branding/cruppy_mark.dart';
import 'theme/card_dealer_theme.dart';

class CardDealerApp extends StatelessWidget {
  const CardDealerApp({required this.homeRepository, super.key});

  final HomeRepository homeRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(repository: homeRepository),
      child: MaterialApp(
        title: cruppyName,
        debugShowCheckedModeBanner: false,
        theme: CardDealerTheme.dark,
        home: const HomePage(),
      ),
    );
  }
}
