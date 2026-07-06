import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/l10n/app_strings.dart';

class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final scheme = Theme.of(context).colorScheme;
    final sections = _sectionsFor(l10n.lang);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(l10n.privacyPolicy),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _IntroCard(lang: l10n.lang),
          const SizedBox(height: 16),
          ...sections.map((s) => _SectionCard(section: s)),
          const SizedBox(height: 8),
          const _DeveloperCard(),
        ],
      ),
    );
  }
}

class _Section {
  final String title;
  final String body;
  const _Section(this.title, this.body);
}

class _IntroCard extends StatelessWidget {
  final String lang;
  const _IntroCard({required this.lang});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = lang == 'ru'
        ? 'Политика конфиденциальности'
        : lang == 'en'
            ? 'Privacy Policy'
            : 'Maxfiylik siyosati';
    final updated = lang == 'ru'
        ? 'Последнее обновление: 6 июля 2026 г.'
        : lang == 'en'
            ? 'Last updated: July 6, 2026'
            : 'Oxirgi yangilanish: 2026-yil 6-iyul';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.navActiveBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.shield_outlined,
                size: 22, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            updated,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final _Section section;
  const _SectionCard({required this.section});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.body,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              height: 1.55,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ishlab chiquvchi bilan bog'lanish",
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          const _ContactRow(
            icon: Icons.person_outline,
            label: 'Ishlab chiquvchi',
            value: 'Fayzullayev Shaxriyor',
          ),
          const _ContactRow(
            icon: Icons.business_outlined,
            label: 'Kompaniya',
            value: 'Gennis company',
          ),
          const _ContactRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: 'shaxriyorcerebry@gmail.com',
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

List<_Section> _sectionsFor(String lang) {
  switch (lang) {
    case 'ru':
      return _ru;
    case 'en':
      return _en;
    default:
      return _uz;
  }
}

const _uz = <_Section>[
  _Section(
    '1. Umumiy qoidalar',
    'Ushbu maxfiylik siyosati "Yoshlar agentligi" mobil ilovasidan (bundan '
        'keyin — "Ilova") foydalanish jarayonida sizning shaxsiy '
        "ma'lumotlaringiz qanday to'planishi, ishlatilishi va himoya "
        "qilinishini tushuntiradi. Ilovadan foydalanish orqali siz ushbu "
        'siyosat shartlariga rozilik bildirasiz.',
  ),
  _Section(
    "2. Biz to'playdigan ma'lumotlar",
    "Ilova quyidagi ma'lumotlarni to'plashi mumkin:\n"
        "• Hisob ma'lumotlari — ism-familiya, elektron pochta, telefon "
        "raqami va lavozim;\n"
        "• Profil rasmi (siz yuklagan taqdirda);\n"
        "• Ish faoliyatiga oid ma'lumotlar — biriktirilgan yoshlar, "
        "uchrashuvlar va hisobotlar;\n"
        "• Texnik ma'lumotlar — qurilma turi, ilova versiyasi va sessiya "
        "ma'lumotlari.",
  ),
  _Section(
    "3. Ma'lumotlardan foydalanish",
    "To'plangan ma'lumotlar quyidagi maqsadlarda ishlatiladi:\n"
        "• Ilovaning asosiy funksiyalarini ta'minlash;\n"
        "• Sizning hisobingizni boshqarish va xavfsizligini ta'minlash;\n"
        "• Xizmat sifatini yaxshilash va texnik nosozliklarni bartaraf etish;\n"
        "• Sizga bildirishnoma va eslatmalar yuborish.",
  ),
  _Section(
    "4. Ma'lumotlarni uchinchi shaxslarga berish",
    "Biz sizning shaxsiy ma'lumotlaringizni uchinchi shaxslarga sotmaymiz "
        "va ijaraga bermaymiz. Ma'lumotlar faqat qonun talab qilgan "
        "hollarda yoki ilovaning ishlashini ta'minlovchi xizmat "
        "ko'rsatuvchilar bilan, maxfiylik shartlari asosida ulashilishi "
        "mumkin.",
  ),
  _Section(
    "5. Ma'lumotlar xavfsizligi",
    "Sizning ma'lumotlaringiz zamonaviy shifrlash va xavfsizlik "
        "choralari yordamida himoyalanadi. Parollar shifrlangan holda "
        "saqlanadi va uzatiladi. Shunga qaramay, internet orqali uzatishning "
        "100% xavfsizligini kafolatlab bo'lmaydi.",
  ),
  _Section(
    "6. Sizning huquqlaringiz",
    "Siz istalgan vaqtda o'z ma'lumotlaringizni ko'rish, tahrirlash yoki "
        "o'chirishni so'rash huquqiga egasiz. Hisobingizni o'chirish yoki "
        "ma'lumotlaringiz bo'yicha savollar uchun quyidagi email orqali "
        "biz bilan bog'laning.",
  ),
  _Section(
    "7. O'zgartirishlar",
    "Ushbu maxfiylik siyosati vaqti-vaqti bilan yangilanishi mumkin. "
        "Muhim o'zgarishlar to'g'risida siz ilova orqali xabardor "
        "qilinasiz. Yangilangan siyosat ushbu sahifada e'lon qilinadi.",
  ),
];

const _ru = <_Section>[
  _Section(
    '1. Общие положения',
    'Настоящая политика конфиденциальности объясняет, как мобильное '
        'приложение «Yoshlar agentligi» (далее — «Приложение») собирает, '
        'использует и защищает ваши персональные данные. Используя '
        'Приложение, вы соглашаетесь с условиями данной политики.',
  ),
  _Section(
    '2. Собираемые данные',
    'Приложение может собирать следующие данные:\n'
        '• Данные учётной записи — ФИО, электронная почта, номер телефона '
        'и должность;\n'
        '• Фото профиля (при загрузке вами);\n'
        '• Рабочие данные — закреплённая молодёжь, встречи и отчёты;\n'
        '• Технические данные — тип устройства, версия приложения и данные '
        'сессии.',
  ),
  _Section(
    '3. Использование данных',
    'Собранные данные используются для следующих целей:\n'
        '• Обеспечение основных функций Приложения;\n'
        '• Управление вашей учётной записью и её безопасность;\n'
        '• Улучшение качества сервиса и устранение неполадок;\n'
        '• Отправка уведомлений и напоминаний.',
  ),
  _Section(
    '4. Передача данных третьим лицам',
    'Мы не продаём и не сдаём в аренду ваши персональные данные третьим '
        'лицам. Данные могут передаваться только по требованию закона или '
        'поставщикам услуг, обеспечивающим работу приложения, на условиях '
        'конфиденциальности.',
  ),
  _Section(
    '5. Безопасность данных',
    'Ваши данные защищены современными методами шифрования и мерами '
        'безопасности. Пароли хранятся и передаются в зашифрованном виде. '
        'Тем не менее, невозможно гарантировать 100% безопасность передачи '
        'через интернет.',
  ),
  _Section(
    '6. Ваши права',
    'Вы вправе в любое время просматривать, редактировать или запрашивать '
        'удаление своих данных. По вопросам удаления учётной записи или '
        'данных свяжитесь с нами по электронной почте ниже.',
  ),
  _Section(
    '7. Изменения',
    'Данная политика конфиденциальности может периодически обновляться. '
        'О существенных изменениях вы будете уведомлены через приложение. '
        'Обновлённая политика публикуется на этой странице.',
  ),
];

const _en = <_Section>[
  _Section(
    '1. General',
    'This privacy policy explains how the "Yoshlar agentligi" mobile '
        'application (the "App") collects, uses and protects your personal '
        'data. By using the App you agree to the terms of this policy.',
  ),
  _Section(
    '2. Data We Collect',
    'The App may collect the following data:\n'
        '• Account data — full name, email, phone number and role;\n'
        '• Profile photo (if you upload one);\n'
        '• Work-related data — assigned youth, meetings and reports;\n'
        '• Technical data — device type, app version and session details.',
  ),
  _Section(
    '3. How We Use Data',
    'Collected data is used for the following purposes:\n'
        '• Providing the core features of the App;\n'
        '• Managing and securing your account;\n'
        '• Improving service quality and fixing technical issues;\n'
        '• Sending you notifications and reminders.',
  ),
  _Section(
    '4. Sharing With Third Parties',
    'We do not sell or rent your personal data to third parties. Data may '
        'only be shared when required by law or with service providers that '
        'operate the App, under confidentiality terms.',
  ),
  _Section(
    '5. Data Security',
    'Your data is protected using modern encryption and security measures. '
        'Passwords are stored and transmitted in encrypted form. However, no '
        'method of transmission over the internet can be guaranteed 100% '
        'secure.',
  ),
  _Section(
    '6. Your Rights',
    'You have the right to view, edit or request deletion of your data at '
        'any time. For account or data deletion requests, contact us via the '
        'email below.',
  ),
  _Section(
    '7. Changes',
    'This privacy policy may be updated from time to time. You will be '
        'notified of significant changes through the App. The updated policy '
        'will be posted on this page.',
  ),
];
