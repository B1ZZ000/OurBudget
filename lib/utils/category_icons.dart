import 'package:material_ui/material_ui.dart';

const List<String> expenseCategories = [
  'Продукты',
  'Кафе и рестораны',
  'Доставка еды',
  'Такси',
  'Общественный транспорт',
  'Автомобиль',
  'Топливо',
  'Жильё',
  'Аренда',
  'Коммунальные услуги',
  'Интернет и связь',
  'Покупки',
  'Одежда и обувь',
  'Дом и быт',
  'Здоровье',
  'Аптека',
  'Спорт',
  'Красота и уход',
  'Развлечения',
  'Кино и мероприятия',
  'Путешествия',
  'Подписки',
  'Образование',
  'Подарки',
  'Питомцы',
  'Переводы',
  'Другое',
];

IconData categoryIcon(String category) {
  switch (category) {
    case 'Продукты':
      return Icons.shopping_basket_outlined;
    case 'Кафе и рестораны':
      return Icons.restaurant_outlined;
    case 'Доставка еды':
      return Icons.delivery_dining_rounded;
    case 'Такси':
      return Icons.local_taxi_outlined;
    case 'Общественный транспорт':
      return Icons.directions_bus_outlined;
    case 'Автомобиль':
      return Icons.directions_car_outlined;
    case 'Топливо':
      return Icons.local_gas_station_outlined;
    case 'Жильё':
    case 'Аренда':
      return Icons.home_outlined;
    case 'Коммунальные услуги':
      return Icons.electrical_services_outlined;
    case 'Интернет и связь':
      return Icons.wifi_rounded;
    case 'Покупки':
      return Icons.shopping_bag_outlined;
    case 'Одежда и обувь':
      return Icons.checkroom_outlined;
    case 'Дом и быт':
      return Icons.chair_outlined;
    case 'Здоровье':
    case 'Аптека':
      return Icons.medical_services_outlined;
    case 'Спорт':
      return Icons.fitness_center_rounded;
    case 'Красота и уход':
      return Icons.spa_outlined;
    case 'Развлечения':
    case 'Кино и мероприятия':
      return Icons.movie_outlined;
    case 'Путешествия':
      return Icons.flight_rounded;
    case 'Подписки':
      return Icons.subscriptions_outlined;
    case 'Образование':
      return Icons.school_outlined;
    case 'Подарки':
      return Icons.card_giftcard_outlined;
    case 'Питомцы':
      return Icons.pets_outlined;
    case 'Переводы':
      return Icons.swap_horiz_rounded;
    case 'Другое':
      return Icons.more_horiz_rounded;
    default:
      return Icons.receipt_long_outlined;
  }
}
