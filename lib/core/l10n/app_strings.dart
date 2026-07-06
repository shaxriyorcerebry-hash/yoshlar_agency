import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  String _t(String uz, String ru, String en) {
    if (lang == 'ru') return ru;
    if (lang == 'en') return en;
    return uz;
  }

  // Bottom nav
  String get navHome => _t('Bosh sahifa', 'Главная', 'Home');
  String get navYouth => _t('Yoshlar', 'Молодёжь', 'Youth');
  String get navMeetings => _t('Uchrashuvlar', 'Встречи', 'Meetings');
  String get navProfile => _t('Profil', 'Профиль', 'Profile');

  // Dashboard
  String get hello => _t('Salom,', 'Привет,', 'Hello,');
  String get recentYouth => _t("So'nggi yoshlar", 'Последние', 'Recent Youth');
  String get viewAll => _t('Barchasi', 'Все', 'View All');
  String get assignedYouth =>
      _t('Biriktirilgan yoshlar', 'Молодёжь', 'Assigned Youth');
  String get meetings => _t('Uchrashuvlar', 'Встречи', 'Meetings');
String get completedSuffix =>
      _t('bajarilgan', 'выполнено', 'completed');
  String get scheduledSuffix =>
      _t('rejalashtirilgan', 'запланировано', 'scheduled');

  // Profile
  String get profile => _t('Profil', 'Профиль', 'Profile');
  String get editProfile =>
      _t('Profil tahrirlash', 'Ред. профиль', 'Edit Profile');
  String get changePassword =>
      _t("Parol o'zgartirish", 'Изменить пароль', 'Change Password');
  String get langTheme =>
      _t("Til va ko'rinish", 'Язык и тема', 'Language & Theme');
  String get sessions => _t('Sessiyalar', 'Сессии', 'Sessions');
  String get privacyPolicy =>
      _t('Maxfiylik siyosati', 'Политика конфиденциальности', 'Privacy Policy');
  String get logout => _t('Chiqish', 'Выйти', 'Logout');
  String get employee => _t('Masul hodim', 'Ответственный', 'Employee');

  // Preferences
  String get theme => _t('Mavzu', 'Тема', 'Theme');
  String get language => _t('Til', 'Язык', 'Language');
  String get systemTheme => _t('Tizim sozlamasi', 'Системная', 'System');
  String get lightThemeLabel => _t('Och', 'Светлая', 'Light');
  String get darkThemeLabel => _t("To'q", 'Тёмная', 'Dark');
  String get uzbek => _t("O'zbek", 'Узбекский', 'Uzbek');
  String get russian => 'Русский';
  String get english => 'English';

  // Youth list
  String get all => _t('Barchasi', 'Все', 'All');
  String get searchHint => _t('Qidirish...', 'Поиск...', 'Search...');
  String get nothingFound =>
      _t('Hech narsa topilmadi', 'Ничего не найдено', 'Nothing found');
  String get filterActive => _t('Faol', 'Активный', 'Active');
  String get filterGraduated => _t('Bitirgan', 'Завершил', 'Graduated');
  String get filterRemoved =>
      _t('Olib tashlangan', 'Удалён', 'Removed');
  String get filterUnseen =>
      _t("Ko'rilmagan", 'Не посещённые', 'Unseen');
  String get unseenYouth =>
      _t("Ko'rilmagan yoshlar", 'Не посещённые', 'Unseen Youth');
  String get errorPrefix => _t('Xatolik:', 'Ошибка:', 'Error:');
  String get retry => _t('Qayta urinish', 'Повторить', 'Retry');
  String get countUnit => _t('ta', 'шт', '');
  String get searchYouthHint => _t(
      "Ism yoki ID bo'yicha qidirish", 'Поиск по имени или ID', 'Search by name or ID');
  String get noPhone =>
      _t('Raqam mavjud emas', 'Номер отсутствует', 'No phone number');

  // Meetings
  String get noMeetings =>
      _t("Uchrashuvlar yo'q", 'Встреч нет', 'No meetings');
  String get rescheduledTo =>
      _t('Yangi sana:', 'Новая дата:', 'Rescheduled:');

  // Meetings – filter labels
  String get meetingDone =>
      _t("O'tkazildi", 'Проведено', 'Conducted');
  String get meetingScheduled =>
      _t('Rejalashtirilgan', 'Запланировано', 'Scheduled');
  String get meetingCancelled =>
      _t('Bekor qilingan', 'Отменено', 'Cancelled');

  // Meetings – date group headers
  String get upcoming  => _t('Kelayotgan',    'Предстоящие',      'Upcoming');
  String get today     => _t('Bugun',          'Сегодня',          'Today');
  String get yesterday => _t('Kecha',          'Вчера',            'Yesterday');
  String get thisWeek  => _t('Bu hafta',       'На этой неделе',   'This Week');
  String get lastWeek  => _t("O'tgan hafta",   'Прошлая неделя',   'Last Week');
  String get earlier   => _t('Oldinroq',       'Ранее',            'Earlier');
}

final l10nProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(settingsProvider).language;
  return AppStrings(lang);
});
