import 'package:flutter/widgets.dart';

import 'app/card_dealer_app.dart';
import 'features/home/data/home_demo_data.dart';
import 'features/home/repository/home_repository.dart';

void main() {
  runApp(
    const CardDealerApp(
      homeRepository: HomeRepository(data: HomeDemoData()),
    ),
  );
}
