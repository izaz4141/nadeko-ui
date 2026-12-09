/// Shared Flutter widgets and portable services for Nadeko apps.
///
/// The package owns mechanism; each app owns policy. Nothing here imports an
/// app, `rinf`, or generated bindings.
library;

export 'src/interfaces/file_type_registry.dart';
export 'src/interfaces/folder_picker.dart';
export 'src/interfaces/host_resolver.dart';
export 'src/interfaces/local_channel.dart';
export 'src/interfaces/log_sink.dart';
export 'src/interfaces/tray_config.dart';
export 'src/interfaces/window_policy.dart';

export 'src/services/app_lifecycle.dart';
export 'src/services/cli_args.dart';
export 'src/services/file_association/file_association_service.dart';
export 'src/services/io/io_service.dart';
export 'src/services/log_service.dart';
export 'src/services/platform_service.dart';
export 'src/services/single_instance.dart';
export 'src/services/tray_service.dart';
export 'src/services/window_service.dart';

export 'src/theme/app_theme.dart';

export 'src/utils/bytes.dart';
export 'src/utils/device.dart';
export 'src/utils/duration.dart';
export 'src/utils/path.dart';
export 'src/utils/strings.dart';
export 'src/utils/url.dart';
export 'src/utils/version.dart';

export 'src/widgets/account_switcher.dart';
export 'src/widgets/alphabet_index_scroller.dart';
export 'src/widgets/app_snackbar.dart';
export 'src/widgets/color_picker_dialog.dart';
export 'src/widgets/empty_state.dart';
export 'src/widgets/language_picker_dialog.dart';
export 'src/widgets/list_button.dart';
export 'src/widgets/list_choice.dart';
export 'src/widgets/list_dropdown.dart';
export 'src/widgets/list_slider.dart';
export 'src/widgets/list_switch.dart';
export 'src/widgets/list_text_field.dart';
export 'src/widgets/media_uploader.dart';
export 'src/widgets/password_text_field.dart';
export 'src/widgets/permission_dialog.dart';
export 'src/widgets/section_header.dart';
export 'src/widgets/sheet.dart';
export 'src/widgets/shimmer.dart';
export 'src/widgets/spin_box.dart';
export 'src/widgets/window_controls.dart';
