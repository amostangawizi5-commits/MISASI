import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

final appLocale = ValueNotifier<Locale>(const Locale('en'));

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizations(Locale('en'));

  String t(String key) => _strings[locale.languageCode]?[key] ?? key;

  static const delegate = _AppLocalizationsDelegate();

  static const _strings = <String, Map<String, String>>{
    'en': {
      'english': 'English',
      'swahili': 'Kiswahili',
      'choose_language': 'Choose language',
      'change_language': 'Change language',
      'home': 'Home',
      'mini_apps': 'Mini Apps',
      'members': 'Members',
      'leaders': 'Leaders',
      'group_leaders': 'Group Leaders',
      'ordinary_members': 'Ordinary Members',
      'no_members': 'No members found',
      'self_care': 'Self Care',
      'events_tab': 'Events',
      'account': 'Account',
      'contributions': 'Contributions',
      'wallet': 'Wallet',
      'welcome_back': 'Welcome Back',
      'good_morning': 'Good Morning,',
      'member': 'MG2021 Member',
      'register_account': 'Register using your MG2021 Account',
      'register': 'Register',
      'quick_access': 'Quick Access',
      'see_all': 'See All →',
      'more_services': 'More Services',
      'election_system': 'Election System',
      'election_system_subtitle': 'View elections and leadership information.',
      'my_contributions': 'My Contributions',
      'view_contributions_subtitle': 'View your contribution balance and history.',
      'login_to_view_contributions': 'Sign in to view your personal contributions.',
      'all_leaders': 'All Leaders',
      'all_leaders_subtitle': 'View all MG2021 group leaders.',
      'send_money': 'Send Money',
      'receive_money': 'Receive Money',
      'loans': 'Loans',
      'leader_announcement': 'Post Announcement',
      'announcements': 'Announcements',
      'share_post': 'Share Post',
      'view_events': 'View Events',
      'view_all': 'View All',
      'view_reels': 'View Reels',
      'reels': 'Community Reels',
      'no_reels': 'No reels have been posted yet.',
      'new_updates': 'Click to see what is new!',
      'community': 'MG2021 Community',
      'events': 'MG2021 Events',
      'mini_app_store': 'Mini App Store',
      'do_more': 'do more with MG2021',
      'featured_apps': 'Top Featured Apps',
      'social_apps': 'Social & Entertainment',
      'all': 'All',
      'services': 'Services',
      'open': 'Open',
      'my_account': 'My Account',
      'help': 'Help',
      'settings': 'Settings',
      'login': 'Login',
      'invalid_credentials': 'Invalid email/phone or password.',
      'no_account': "Don't have an MG2021 account?",
      'register_now': 'Register now to get started!',
      'have_account': 'Already have an MG2021 account?',
      'create_account': 'Create Account',
      'phone_username': 'Phone Number or Username',
      'password': 'Password',
      'continue': 'Continue',
      'ready_mg': 'Ready for\nMG2021?',
    },
    'sw': {
      'english': 'English',
      'swahili': 'Kiswahili',
      'choose_language': 'Chagua lugha',
      'change_language': 'Badilisha lugha',
      'home': 'Mwanzo',
      'mini_apps': 'Mini Apps',
      'members': 'Wanachama',
      'leaders': 'Viongozi',
      'group_leaders': 'Viongozi wa kikundi',
      'ordinary_members': 'Wanachama wa kawaida',
      'no_members': 'Hakuna wanachama waliopatikana',
      'self_care': 'Msaada',
      'events_tab': 'Matukio',
      'account': 'Akaunti',
      'contributions': 'Michango',
      'wallet': 'Mkoba',
      'welcome_back': 'Karibu tena',
      'good_morning': 'Habari za asubuhi,',
      'member': 'Mwanachama MG2021',
      'register_account': 'Jisajili kutumia Akaunti yako ya MG2021',
      'register': 'Jisajili',
      'quick_access': 'Huduma za Haraka',
      'see_all': 'Ona Zote →',
      'more_services': 'Huduma zaidi',
      'election_system': 'Mfumo wa Uchaguzi',
      'election_system_subtitle': 'Ona uchaguzi na taarifa za uongozi.',
      'my_contributions': 'Michango yangu',
      'view_contributions_subtitle': 'Ona salio na historia ya michango yako.',
      'login_to_view_contributions': 'Ingia kuona michango yako binafsi.',
      'all_leaders': 'Viongozi wote',
      'all_leaders_subtitle': 'Ona viongozi wote wa kikundi cha MG2021.',
      'send_money': 'Tuma Pesa',
      'receive_money': 'Pokea Pesa',
      'loans': 'Mikopo',
      'leader_announcement': 'Toa Tangazo',
      'announcements': 'Matangazo',
      'share_post': 'Shiriki Post',
      'view_events': 'Ona Matukio',
      'view_all': 'Ona Zote',
      'view_reels': 'Ona Reels',
      'reels': 'Reels za Jumuiya',
      'no_reels': 'Hakuna reels zilizowekwa bado.',
      'new_updates': 'Bofya kuona yaliyo mapya!',
      'community': 'Jumuiya ya MG2021',
      'events': 'Matukio ya MG2021',
      'mini_app_store': 'Duka la Mini Apps',
      'do_more': 'fanya zaidi na MG2021',
      'featured_apps': 'Apps Maarufu',
      'social_apps': 'Mitandao na Burudani',
      'all': 'Zote',
      'services': 'Huduma',
      'open': 'Fungua',
      'my_account': 'Akaunti Yangu',
      'help': 'Msaada',
      'settings': 'Mipangilio',
      'login': 'Ingia',
      'invalid_credentials': 'Barua pepe/namba ya simu au nenosiri si sahihi.',
      'no_account': 'Hakuna akaunti ya MG2021?',
      'register_now': 'Jisajili sasa ili kuanza!',
      'have_account': 'Una akaunti ya MG2021?',
      'create_account': 'Fungua Akaunti',
      'phone_username': 'Namba ya Simu au Username',
      'password': 'Nenosiri',
      'continue': 'Endelea',
      'ready_mg': 'Uko tayari kwa MG2021?',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'sw'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
