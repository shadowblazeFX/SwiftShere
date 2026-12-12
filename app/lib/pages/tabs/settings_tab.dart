import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/gen/assets.gen.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/pages/fluffy_picker_page.dart';
import 'package:localsend_app/pages/tabs/settings_tab_controller.dart';
import 'package:localsend_app/provider/network/server/server_provider.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/provider/version_provider.dart';
import 'package:localsend_app/util/alias_generator.dart';
import 'package:localsend_app/util/device_type_ext.dart';
import 'package:localsend_app/util/native/device_info_helper.dart';
import 'package:localsend_app/util/native/macos_channel.dart';
import 'package:localsend_app/util/native/pick_directory_path.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/widget/custom_dropdown_button.dart';
import 'package:localsend_app/widget/dialogs/encryption_disabled_notice.dart';
import 'package:localsend_app/widget/dialogs/pin_dialog.dart';
import 'package:localsend_app/widget/dialogs/quick_save_from_favorites_notice.dart';
import 'package:localsend_app/widget/dialogs/quick_save_notice.dart';
import 'package:localsend_app/widget/dialogs/text_field_tv.dart';
import 'package:localsend_app/widget/dialogs/text_field_with_actions.dart';
import 'package:localsend_app/widget/dpad_focus.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:localsend_isolates/constants.dart';
import 'package:localsend_isolates/model/device.dart';
import 'package:localsend_isolates/util/content_uri_helper.dart';
import 'package:refena_flutter/refena_flutter.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab();

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => settingsTabControllerProvider,
      builder: (context, vm) {
        final ref = context.ref;
        final theme = Theme.of(context);
        final cs = theme.colorScheme;
        final isRunning = vm.serverState != null;
        final needsRestart =
            vm.serverState != null &&
            (vm.serverState!.alias != vm.settings.alias ||
                vm.serverState!.port != vm.settings.port ||
                vm.serverState!.https != vm.settings.https);

        return ResponsiveListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 18),
              child: Text(
                t.settingsTab.title,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),

            // 1. RECEIVE FILES — All receive & advanced options ALWAYS visible (no hidden toggle)
            _SettingsSection(
              icon: Icons.download_rounded,
              title: 'Receive Files',
              children: [
                if (checkPlatformWithFileSystem())
                  _SettingsEntry(
                    label: t.settingsTab.receive.destination,
                    description: 'Choose where incoming files are stored',
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: theme.inputDecorationTheme.fillColor,
                        shape: RoundedRectangleBorder(borderRadius: theme.inputDecorationTheme.borderRadius),
                        foregroundColor: cs.onSurface,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      onPressed: () async {
                        final result = await FluffyPickerPage.pickDirectory(
                          context,
                          title: t.settingsTab.receive.destination,
                          initialPath: vm.settings.destination,
                          requireWritable: true,
                          allowResetToDefault: vm.settings.destination != null,
                        );
                        if (result == null) return;

                        if (result.resetToDefault) {
                          await ref.notifier(settingsProvider).setDestination(null);
                          if (defaultTargetPlatform == TargetPlatform.macOS) {
                            await removeExistingDestinationAccess();
                          }
                          return;
                        }

                        final String? directory = result.fallbackToSystemPicker
                            ? await pickDirectoryPathSystem()
                            : result.directoryPath;
                        if (directory != null) {
                          if (defaultTargetPlatform == TargetPlatform.macOS) {
                            await persistDestinationFolderAccess(directory);
                          }
                          await ref.notifier(settingsProvider).setDestination(directory);
                        }
                      },
                      child: Text(
                        vm.settings.destination != null
                            ? (ContentUriHelper.tryConvertToFilePath(vm.settings.destination!) ?? vm.settings.destination!)
                            : t.settingsTab.receive.downloads,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                _BooleanEntry(
                  label: t.settingsTab.receive.quickSave,
                  description: 'Accept incoming transfers automatically',
                  value: vm.settings.quickSave,
                  onChanged: (b) async {
                    final old = vm.settings.quickSave;
                    await ref.notifier(settingsProvider).setQuickSave(b);
                    if (b) {
                      await ref.notifier(settingsProvider).setQuickSaveFromFavorites(false);
                    }
                    if (!old && b && context.mounted) {
                      await QuickSaveNotice.open(context);
                    }
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.receive.quickSaveFromFavorites,
                  description: 'Auto-accept transfers from trusted devices',
                  value: vm.settings.quickSaveFromFavorites,
                  onChanged: (b) async {
                    final old = vm.settings.quickSaveFromFavorites;
                    await ref.notifier(settingsProvider).setQuickSaveFromFavorites(b);
                    if (b) {
                      await ref.notifier(settingsProvider).setQuickSave(false);
                    }
                    if (!old && b && context.mounted) {
                      await QuickSaveFromFavoritesNotice.open(context);
                    }
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.receive.requirePin,
                  description: vm.settings.receivePin != null ? 'PIN protection enabled' : 'Require a PIN before receiving files',
                  value: vm.settings.receivePin != null,
                  onChanged: (b) async {
                    final currentPIN = vm.settings.receivePin;
                    if (currentPIN != null) {
                      await ref.notifier(settingsProvider).setReceivePin(null);
                    } else {
                      final String? newPin = await showDialog<String>(
                        context: context,
                        builder: (_) => const PinDialog(
                          obscureText: false,
                          generateRandom: false,
                        ),
                      );
                      if (newPin != null && newPin.isNotEmpty) {
                        await ref.notifier(settingsProvider).setReceivePin(newPin);
                      }
                    }
                    if (ref.read(serverProvider) != null) {
                      await ref.notifier(serverProvider).restartServerFromSettings();
                    }
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.receive.autoFinish,
                  description: 'Close transfer screen once download completes',
                  value: vm.settings.autoFinish,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setAutoFinish(b);
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.receive.saveToHistory,
                  description: 'Keep a log of recently received files',
                  value: vm.settings.saveToHistory,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setSaveToHistory(b);
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.receive.verifyChecksums,
                  description: 'Verify file integrity hashes after transfer',
                  value: vm.settings.verifyChecksums,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setVerifyChecksums(b);
                    if (ref.read(serverProvider) != null) {
                      await ref.notifier(serverProvider).restartServerFromSettings();
                    }
                  },
                ),
                if (checkPlatformWithGallery())
                  _BooleanEntry(
                    label: t.settingsTab.receive.saveToGallery,
                    description: 'Add received photos and videos to device gallery',
                    value: vm.settings.saveToGallery,
                    onChanged: (b) async {
                      await ref.notifier(settingsProvider).setSaveToGallery(b);
                    },
                  ),
              ],
            ),

            // 2. DEVICE & TRANSFER — Streamlined network & transfer controls
            _SettingsSection(
              icon: Icons.wifi_tethering_rounded,
              title: 'Device & Transfer',
              children: [
                if (needsRestart)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: cs.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t.settingsTab.network.needRestart,
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.warning, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                _SettingsEntry(
                  label: t.settingsTab.network.server,
                  description: isRunning ? 'Running on port ${vm.serverState!.port}' : t.general.offline,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.inputDecorationTheme.fillColor,
                      borderRadius: theme.inputDecorationTheme.borderRadius,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!isRunning)
                          Tooltip(
                            message: t.general.start,
                            child: IconButton(
                              onPressed: () => vm.onTapStartServer(context),
                              icon: const Icon(Icons.play_arrow_rounded),
                            ),
                          )
                        else
                          Tooltip(
                            message: t.general.restart,
                            child: IconButton(
                              onPressed: () => vm.onTapRestartServer(context),
                              icon: const Icon(Icons.refresh_rounded),
                            ),
                          ),
                        Tooltip(
                          message: t.general.stop,
                          child: IconButton(
                            onPressed: isRunning ? vm.onTapStopServer : null,
                            icon: const Icon(Icons.stop_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _SettingsEntry(
                  label: t.settingsTab.network.alias,
                  description: 'Visible name on your local Wi-Fi',
                  child: TextFieldWithActions(
                    name: t.settingsTab.network.alias,
                    controller: vm.aliasController,
                    allowEmpty: false,
                    onSubmitted: (confirmedAlias) async {
                      final alias = confirmedAlias.trim();
                      vm.aliasController.text = alias;
                      await ref.notifier(settingsProvider).setAlias(alias);
                    },
                    actions: [
                      Tooltip(
                        message: t.settingsTab.network.generateRandomAlias,
                        child: IconButton(
                          onPressed: () {
                            final randomAlias = generateRandomAlias();
                            vm.aliasController.text = randomAlias;
                          },
                          icon: const Icon(Icons.casino_rounded),
                        ),
                      ),
                      Builder(
                        builder: (dialogContext) => Tooltip(
                          message: t.settingsTab.network.useSystemName,
                          child: IconButton(
                            onPressed: () async {
                              final systemName = await getDeviceName();
                              if (systemName == null || !dialogContext.mounted) return;
                              final isDialogOpen = ModalRoute.of(dialogContext)?.isCurrent ?? false;
                              if (!isDialogOpen) return;
                              vm.aliasController.text = systemName;
                            },
                            icon: const Icon(Icons.smartphone_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _SettingsEntry(
                  label: t.settingsTab.network.deviceType,
                  child: CustomDropdownButton<DeviceType>(
                    value: vm.deviceInfo.deviceType,
                    items: DeviceType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        alignment: Alignment.center,
                        child: Icon(type.icon),
                      );
                    }).toList(),
                    onChanged: (type) async {
                      await ref.notifier(settingsProvider).setDeviceType(type);
                    },
                  ),
                ),
                _BooleanEntry(
                  label: t.settingsTab.network.encryption,
                  description: 'Encrypt local transfers with TLS / HTTPS',
                  value: vm.settings.https,
                  onChanged: (b) async {
                    final old = vm.settings.https;
                    await ref.notifier(settingsProvider).setHttps(b);
                    if (old && !b && context.mounted) {
                      await EncryptionDisabledNotice.open(context);
                    }
                  },
                ),
                _SettingsEntry(
                  label: t.settingsTab.network.port,
                  description: vm.settings.port != defaultPort ? t.settingsTab.network.portWarning(defaultPort: defaultPort) : null,
                  child: TextFieldTv(
                    name: t.settingsTab.network.port,
                    controller: vm.portController,
                    onChanged: (s) async {
                      final port = int.tryParse(s);
                      if (port != null) {
                        await ref.notifier(settingsProvider).setPort(port);
                      }
                    },
                  ),
                ),
                _BooleanEntry(
                  label: t.settingsTab.send.shareViaLinkAutoAccept,
                  description: 'Allow browser downloads without manual prompt',
                  value: vm.settings.shareViaLinkAutoAccept,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setShareViaLinkAutoAccept(b);
                  },
                ),
                _BooleanEntry(
                  label: t.settingsTab.send.createChecksums,
                  description: 'Attach SHA-256 verification when sending files',
                  value: vm.settings.createChecksums,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setCreateChecksums(b);
                  },
                ),
              ],
            ),

            // 3. APPEARANCE — Essential visual preferences only
            _SettingsSection(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              children: [
                _SettingsEntry(
                  label: t.settingsTab.general.brightness,
                  child: CustomDropdownButton<ThemeMode>(
                    value: vm.settings.theme,
                    items: vm.themeModes.map((mode) {
                      return DropdownMenuItem(
                        value: mode,
                        alignment: Alignment.center,
                        child: Text(mode.humanName),
                      );
                    }).toList(),
                    onChanged: (mode) => vm.onChangeTheme(context, mode),
                  ),
                ),
                _SettingsEntry(
                  label: t.settingsTab.general.color,
                  child: CustomDropdownButton<ColorMode>(
                    value: vm.settings.colorMode,
                    items: vm.colorModes.map((colorMode) {
                      return DropdownMenuItem(
                        value: colorMode,
                        alignment: Alignment.center,
                        child: Text(colorMode.humanName, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (colorMode) => vm.onChangeColorMode(context, colorMode),
                  ),
                ),
                _BooleanEntry(
                  label: t.settingsTab.general.animations,
                  description: 'Disable for extra snappiness on low-RAM devices',
                  value: vm.settings.enableAnimations,
                  onChanged: (b) async {
                    await ref.notifier(settingsProvider).setEnableAnimations(b);
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Assets.img.logo128.image(width: 48, height: 48),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'SWIFTSHERE',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.6),
            ),
            const SizedBox(height: 2),
            ref
                .watch(versionProvider)
                .maybeWhen(
                  data: (version) => Text(
                    'v${version.version}  ·  Offline LAN Transfer & File Manager',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),
            const SizedBox(height: 60),
          ],
        );
      },
    );
  }
}

class _SettingsEntry extends StatelessWidget {
  final String label;
  final Widget child;
  final String? description;

  const _SettingsEntry({required this.label, required this.child, this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    description!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 152,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// D-pad & touch friendly toggle row. Pressing Enter/Select on TV or tapping anywhere toggles the switch.
class _BooleanEntry extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;

  const _BooleanEntry({
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DpadFocusable(
        borderRadius: BorderRadius.circular(12),
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeFocus(
                child: Switch(
                  value: value,
                  onChanged: onChanged,
                  activeTrackColor: theme.colorScheme.primary,
                  activeThumbColor: theme.colorScheme.onPrimary,
                  inactiveThumbColor: theme.colorScheme.outline,
                  inactiveTrackColor: theme.colorScheme.surface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 17, color: cs.primary),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

extension on ThemeMode {
  String get humanName {
    switch (this) {
      case ThemeMode.system:
        return t.settingsTab.general.brightnessOptions.system;
      case ThemeMode.light:
        return t.settingsTab.general.brightnessOptions.light;
      case ThemeMode.dark:
        return t.settingsTab.general.brightnessOptions.dark;
    }
  }
}

extension on ColorMode {
  String get humanName {
    return switch (this) {
      ColorMode.system => t.settingsTab.general.colorOptions.system,
      ColorMode.localsend => t.appName,
      ColorMode.oled => t.settingsTab.general.colorOptions.oled,
      ColorMode.custom => t.settingsTab.general.colorOptions.custom,
    };
  }
}
