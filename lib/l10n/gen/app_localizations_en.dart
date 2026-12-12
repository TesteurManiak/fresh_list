// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get add_grocery => 'Add';

  @override
  String get added => 'Added';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear_all => 'Clear all';

  @override
  String get clear_all_confirmation_message =>
      'This will permanently delete all items in your grocery list.';

  @override
  String get clear_all_confirmation_title => 'Clear all items?';

  @override
  String get close => 'Close';

  @override
  String get coming_soon => 'Coming soon — stay tuned!';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get create => 'Create';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get edit_grocery => 'Edit';

  @override
  String get empty_grocery_list =>
      'Your grocery list is empty.\nAdd items by clicking the \"+\" button.';

  @override
  String get frequent_suggestions => 'Frequent suggestions';

  @override
  String get generic_error => 'An error occurred. Please try again later.';

  @override
  String get import_action => 'Import';

  @override
  String get import_clipboard_empty => 'Clipboard is empty';

  @override
  String import_detected_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ready to import',
      one: '1 item ready to import',
      zero: 'No items detected',
    );
    return '$_temp0';
  }

  @override
  String get import_list_hint => 'Paste items, one per line…';

  @override
  String get import_list_title => 'Import list';

  @override
  String get import_paste_clipboard => 'Paste from clipboard';

  @override
  String item_edited(String content) {
    return 'Updated \"$content\"';
  }

  @override
  String get language_en => 'English';

  @override
  String get language_fr => 'French';

  @override
  String get list_name_hint => 'List name';

  @override
  String get lists_title => 'Your lists';

  @override
  String get mark_as_bought => 'Mark as bought';

  @override
  String get nearby_add => 'Add';

  @override
  String get nearby_connect => 'Connect';

  @override
  String get nearby_connected => 'Connected';

  @override
  String get nearby_connecting => 'Connecting';

  @override
  String get nearby_connection_failed => 'Connection failed';

  @override
  String nearby_devices(int count) {
    return 'Nearby devices ($count)';
  }

  @override
  String nearby_item_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: '0 item',
    );
    return '$_temp0';
  }

  @override
  String nearby_items_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added',
      one: '1 item added',
      zero: 'No new items added',
    );
    return '$_temp0';
  }

  @override
  String nearby_list_received_message(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items to your list?',
      one: 'Add 1 item to your list?',
      zero: 'The shared list is empty.',
    );
    return '$_temp0';
  }

  @override
  String nearby_list_received_title(String name) {
    return '$name shared a list';
  }

  @override
  String nearby_list_sent(String name) {
    return 'List sent to $name';
  }

  @override
  String get nearby_my_list => 'My list';

  @override
  String get nearby_retry => 'Restart nearby sharing';

  @override
  String get nearby_retry_connection => 'Retry';

  @override
  String get nearby_searching => 'Looking for nearby devices…';

  @override
  String get nearby_send_list => 'Send list';

  @override
  String get nearby_share_grocery_list => 'Share Grocery List';

  @override
  String get nearby_transfer_unavailable =>
      'List transfer is not available yet.';

  @override
  String get new_list => 'New list';

  @override
  String get new_release_available => 'A new release is available!';

  @override
  String no_mail_app(String email) {
    return 'No mail app. Write to $email';
  }

  @override
  String get no_updates_available => 'No updates available';

  @override
  String get product_name => 'Product name';

  @override
  String get quick_action_delete => 'Delete';

  @override
  String get quick_action_edit => 'Edit';

  @override
  String get quick_action_share => 'Share';

  @override
  String get settings_about_title => 'About';

  @override
  String get settings_check_for_updates => 'Check for updates';

  @override
  String get settings_color_title => 'Color style';

  @override
  String get settings_data_title => 'Data';

  @override
  String get settings_import_list => 'Import list';

  @override
  String get settings_language_title => 'Language';

  @override
  String get settings_preferences_title => 'Preferences';

  @override
  String get settings_report_issue => 'Report an issue';

  @override
  String get settings_support_title => 'Support';

  @override
  String get settings_theme_color_amber => 'Amber';

  @override
  String get settings_theme_color_blue => 'Blue';

  @override
  String get settings_theme_color_blue_grey => 'Blue Grey';

  @override
  String get settings_theme_color_brown => 'Brown';

  @override
  String get settings_theme_color_cyan => 'Cyan';

  @override
  String get settings_theme_color_deep_orange => 'Deep Orange';

  @override
  String get settings_theme_color_deep_purple => 'Deep Purple';

  @override
  String get settings_theme_color_dynamic => 'Dynamic';

  @override
  String get settings_theme_color_green => 'Green';

  @override
  String get settings_theme_color_indigo => 'Indigo';

  @override
  String get settings_theme_color_light_blue => 'Light Blue';

  @override
  String get settings_theme_color_light_green => 'Light Green';

  @override
  String get settings_theme_color_lime => 'Lime';

  @override
  String get settings_theme_color_orange => 'Orange';

  @override
  String get settings_theme_color_pink => 'Pink';

  @override
  String get settings_theme_color_purple => 'Purple';

  @override
  String get settings_theme_color_red => 'Red';

  @override
  String get settings_theme_color_teal => 'Teal';

  @override
  String get settings_theme_color_yellow => 'Yellow';

  @override
  String get settings_theme_title => 'Theme';

  @override
  String get settings_title => 'Settings';

  @override
  String get support_email_subject => 'Something wrong with FreshList';

  @override
  String get switch_list_tooltip => 'Switch list';

  @override
  String get theme_mode_dark => 'Dark';

  @override
  String get theme_mode_light => 'Light';

  @override
  String get theme_mode_system => 'System';

  @override
  String get update => 'Update';
}
