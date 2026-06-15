import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../widgets/glass_card.dart';

/// Settings Screen — app preferences, profile, notifications.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final profile = appState.profile;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── HEADER ─────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Settings', style: context.headlineMedium),
                      const SizedBox(height: 2),
                      Text('Customize your experience', style: context.bodyMedium),
                    ],
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                      boxShadow: AppTheme.glowShadow(AppTheme.royalBlue, blur: 16),
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ─── PROFILE CARD ────────────────────────────────────
              GestureDetector(
                onTap: () => _showEditProfileDialog(context, appState),
                child: GlassCard(
                  glowColor: AppTheme.royalBlue,
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name.isNotEmpty ? profile.name : 'Ritz',
                              style: context.titleMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email.isNotEmpty ? profile.email : 'ritz@sleepeco.com',
                              style: context.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Height: ${appState.selectedUnit == 'Metric' ? '${profile.heightCm.round()} cm' : '${(profile.heightCm / 30.48).floor()}\'${((profile.heightCm % 30.48) / 2.54).round()}"'}  •  Weight: ${appState.selectedUnit == 'Metric' ? '${profile.weightKg.round()} kg' : '${(profile.weightKg * 2.20462).round()} lbs'}',
                              style: context.bodySmall.copyWith(color: AppTheme.brightCyan, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_rounded, color: AppTheme.royalBlue, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── NOTIFICATIONS ───────────────────────────────────
              Text('NOTIFICATIONS & SCHEDULES', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    _buildToggleRow(
                      icon: Icons.notifications_rounded,
                      iconColor: AppTheme.royalBlue,
                      title: 'Push Notifications',
                      subtitle: 'Sleep scores, insights, reminders',
                      value: appState.notificationsEnabled,
                      onChanged: (v) => appState.notificationsEnabled = v,
                    ),
                    _divider(),
                    _buildToggleRow(
                      icon: Icons.bedtime_rounded,
                      iconColor: AppTheme.brightCyan,
                      title: 'Sleep Reminder',
                      subtitle: 'Alerts at ${appState.sleepReminderTime.format(context)}',
                      value: appState.sleepReminderEnabled,
                      onChanged: (v) => appState.sleepReminderEnabled = v,
                      trailing: appState.sleepReminderEnabled
                          ? TextButton(
                              onPressed: () => _pickReminderTime(context, appState),
                              child: Text(
                                'Set Time',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.brightCyan,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ─── DEVICE SETTINGS ─────────────────────────────────
              Text('DEVICE & SENSORS', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    _buildToggleRow(
                      icon: Icons.watch_rounded,
                      iconColor: AppTheme.success,
                      title: 'Wrist Detection',
                      subtitle: 'Auto-detect sleep from wrist sensors',
                      value: appState.wristDetection,
                      onChanged: (v) => appState.wristDetection = v,
                    ),
                    _divider(),
                    GestureDetector(
                      onTap: () => _showDeviceScannerSheet(context, appState),
                      behavior: HitTestBehavior.opaque,
                      child: _buildRowItem(
                        icon: Icons.bluetooth_rounded,
                        iconColor: AppTheme.purple,
                        title: 'Connected Devices',
                        subtitle: appState.connectedDevice == 'None'
                            ? 'No wearable connected'
                            : '${appState.connectedDevice} (Battery: ${appState.deviceBattery}%)',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (appState.connectedDevice != 'None') ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: appState.syncStatus == 'Synced'
                                      ? AppTheme.success.withOpacity(0.12)
                                      : AppTheme.amber.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                ),
                                child: Text(
                                  appState.syncStatus,
                                  style: AppTheme.labelBold.copyWith(
                                    color: appState.syncStatus == 'Synced' ? AppTheme.success : AppTheme.amber,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ─── DISPLAY PREFERENCES ─────────────────────────────
              Text('DISPLAY', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    _buildToggleRow(
                      icon: Icons.dark_mode_rounded,
                      iconColor: AppTheme.purple,
                      title: 'Dark Mode',
                      subtitle: 'Always on for optimal melatonin health',
                      value: appState.isDarkMode,
                      onChanged: (v) => appState.toggleTheme(),
                    ),
                    _divider(),
                    _buildRowItem(
                      icon: Icons.straighten_rounded,
                      iconColor: AppTheme.amber,
                      title: 'Unit System',
                      subtitle: appState.selectedUnit,
                      trailing: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          appState.selectedUnit = appState.selectedUnit == 'Metric' ? 'Imperial' : 'Metric';
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                            border: Border.all(color: AppTheme.glassBorder),
                          ),
                          child: Text(
                            appState.selectedUnit,
                            style: context.bodySmall.copyWith(color: context.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ─── DATA & PRIVACY ──────────────────────────────────
              Text('DATA & PRIVACY', style: AppTheme.labelBold),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _exportBiometricData(context),
                      behavior: HitTestBehavior.opaque,
                      child: _buildRowItem(
                        icon: Icons.upload_rounded,
                        iconColor: AppTheme.brightCyan,
                        title: 'Export Health Data',
                        subtitle: 'Download all your biometric history',
                        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
                      ),
                    ),
                    _divider(),
                    GestureDetector(
                      onTap: () => _showPrivacyControlsDialog(context),
                      behavior: HitTestBehavior.opaque,
                      child: _buildRowItem(
                        icon: Icons.shield_rounded,
                        iconColor: AppTheme.success,
                        title: 'Privacy Controls',
                        subtitle: 'Manage your cloud sharing',
                        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
                      ),
                    ),
                    _divider(),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        appState.logOut();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: _buildRowItem(
                        icon: Icons.logout_rounded,
                        iconColor: AppTheme.danger,
                        title: 'Logout',
                        subtitle: 'Sign out of your Ritz Sleep account',
                        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ─── APP VERSION ─────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Text('Ritz Sleep', style: context.bodyLarge.copyWith(color: AppTheme.royalBlue, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Version 2.0.0 • Advanced Human Optimization', style: context.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => Divider(color: context.border, height: 1);

  Widget _buildToggleRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing != null) ...[
            trailing,
            const SizedBox(width: 4),
          ],
          Switch(
            value: value,
            activeColor: AppTheme.royalBlue,
            activeTrackColor: AppTheme.royalBlue.withOpacity(0.3),
            inactiveTrackColor: Theme.of(context).cardColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildRowItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  // ─── TIME PICKER FOR SLEEP REMINDER ──────────────────────────────
  void _pickReminderTime(BuildContext context, AppStateProvider appState) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: appState.sleepReminderTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppTheme.royalBlue,
              onPrimary: Colors.white,
              surface: AppTheme.cardDark,
              onSurface: AppTheme.textPrimary,
            ),
            dialogBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      appState.updateSleepReminderTime(picked);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sleep reminder scheduled for ${picked.format(context)}'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  // ─── EDIT PROFILE DIALOG ──────────────────────────────────────────
  void _showEditProfileDialog(BuildContext context, AppStateProvider appState) {
    final profile = appState.profile;
    final nameCtrl = TextEditingController(text: profile.name);
    final emailCtrl = TextEditingController(text: profile.email);
    
    final heightVal = appState.selectedUnit == 'Metric' 
        ? profile.heightCm.round().toString()
        : (profile.heightCm / 2.54).round().toString();
    final weightVal = appState.selectedUnit == 'Metric'
        ? profile.weightKg.round().toString()
        : (profile.weightKg * 2.20462).round().toString();

    final heightCtrl = TextEditingController(text: heightVal);
    final weightCtrl = TextEditingController(text: weightVal);

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: GlassCard(
            glowColor: AppTheme.royalBlue,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.royalBlue.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded, color: AppTheme.royalBlue, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Edit Profile Metrics',
                      style: context.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildFieldLabel('Full Name'),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  style: TextStyle(color: context.textPrimary, fontSize: 14),
                  decoration: _inputDeco(
                    hint: 'Enter your name',
                    icon: Icons.badge_outlined,
                  ),
                ),
                const SizedBox(height: 16),

                _buildFieldLabel('Email Address'),
                const SizedBox(height: 6),
                TextField(
                  controller: emailCtrl,
                  style: TextStyle(color: context.textPrimary, fontSize: 14),
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDeco(
                    hint: 'Enter your email',
                    icon: Icons.mail_outline_rounded,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Height (${appState.selectedUnit == 'Metric' ? 'cm' : 'inches'})'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: heightCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: context.textPrimary, fontSize: 14),
                            decoration: _inputDeco(
                              hint: '170',
                              icon: Icons.height_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Weight (${appState.selectedUnit == 'Metric' ? 'kg' : 'lbs'})'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: weightCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: context.textPrimary, fontSize: 14),
                            decoration: _inputDeco(
                              hint: '70',
                              icon: Icons.scale_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      child: Text(
                        'Cancel',
                        style: context.bodyMedium.copyWith(
                          color: context.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        final double inputHeight = double.tryParse(heightCtrl.text) ?? 170.0;
                        final double inputWeight = double.tryParse(weightCtrl.text) ?? 70.0;

                        double finalHeight = inputHeight;
                        double finalWeight = inputWeight;
                        if (appState.selectedUnit == 'Imperial') {
                          finalHeight = inputHeight * 2.54;
                          finalWeight = inputWeight / 2.20462;
                        }

                        appState.updateProfile(profile.copyWith(
                          name: nameCtrl.text,
                          email: emailCtrl.text,
                          heightCm: finalHeight,
                          weightKg: finalWeight,
                        ));

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profile details updated! 👤'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                      ),
                      child: const Text(
                        'Save Metrics',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: context.bodySmall.copyWith(
        fontWeight: FontWeight.bold,
        color: context.textSecondary,
        fontSize: 11,
      ),
    );
  }

  InputDecoration _inputDeco({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.textMuted, fontSize: 13),
      prefixIcon: Icon(icon, size: 16, color: AppTheme.royalBlue),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: context.surface.withOpacity(0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.royalBlue, width: 1.5),
      ),
    );
  }

  // ─── BLUETOOTH DEVICES DIALOG SHEET ────────────────────────────────
  void _showDeviceScannerSheet(BuildContext context, AppStateProvider appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final localAppState = context.watch<AppStateProvider>();

            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusMd)),
                border: Border.all(color: context.border),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.glassBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Connected Wearable',
                          style: context.titleMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (localAppState.isScanning)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.brightCyan),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: AppTheme.brightCyan),
                            onPressed: () {
                              setSheetState(() {});
                              localAppState.startScanning();
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Current device view
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            localAppState.connectedDevice == 'None'
                                ? Icons.watch_off_rounded
                                : Icons.watch_rounded,
                            color: localAppState.connectedDevice == 'None' ? AppTheme.textMuted : AppTheme.success,
                            size: 26,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localAppState.connectedDevice == 'None'
                                      ? 'No Wearable Connected'
                                      : localAppState.connectedDevice,
                                  style: context.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  localAppState.connectedDevice == 'None'
                                      ? 'Connect a device to stream live metrics'
                                      : 'Status: ${localAppState.syncStatus} • Battery: ${localAppState.deviceBattery}%',
                                  style: context.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (localAppState.connectedDevice != 'None') ...[
                            TextButton(
                              onPressed: () {
                                localAppState.syncDeviceData();
                              },
                              child: const Text('Sync', style: TextStyle(color: AppTheme.brightCyan)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.link_off_rounded, color: AppTheme.danger),
                              onPressed: () {
                                localAppState.disconnectDevice();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('AVAILABLE DEVICES', style: AppTheme.labelBold),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Scanned devices
                  Expanded(
                    child: localAppState.isScanning
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(color: AppTheme.royalBlue),
                                const SizedBox(height: 14),
                                Text('Scanning for low-energy wearables...', style: TextStyle(color: context.textMuted)),
                              ],
                            ),
                          )
                        : localAppState.scannedDevices.isEmpty
                            ? Center(
                                child: TextButton.icon(
                                  icon: const Icon(Icons.search_rounded),
                                  label: const Text('Scan for Nearby Wearables'),
                                  onPressed: () => localAppState.startScanning(),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                itemCount: localAppState.scannedDevices.length,
                                itemBuilder: (context, i) {
                                  final dev = localAppState.scannedDevices[i];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                      border: Border.all(color: AppTheme.glassBorder),
                                    ),
                                    child: ListTile(
                                      title: Text(dev['name'], style: TextStyle(fontWeight: FontWeight.bold, color: context.textPrimary)),
                                      subtitle: Text('Signal: ${dev['signal']} dBm • Battery: ${dev['battery']}%', style: TextStyle(color: context.textMuted)),
                                      trailing: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.royalBlue.withOpacity(0.2),
                                          side: BorderSide(color: AppTheme.royalBlue.withOpacity(0.5)),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                                        ),
                                        onPressed: () {
                                          localAppState.connectDevice(dev['name'], dev['battery']);
                                        },
                                        child: const Text('Connect', style: TextStyle(color: Colors.white, fontSize: 11)),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── EXPORT HEALTH DATA SIMULATOR ─────────────────────────────────
  void _exportBiometricData(BuildContext context) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future.delayed(const Duration(seconds: 2), () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ritz Health Data exported successfully (CSV format)! 📂'),
                  backgroundColor: AppTheme.success,
                ),
              );
            });

            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppTheme.brightCyan),
                  const SizedBox(height: 20),
                  Text('Compiling historical biometric logs...', style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Calculating sleep scores and HRV variances...', style: TextStyle(color: context.textMuted, fontSize: 11)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── PRIVACY POLICY CONTROLS DIALOG ──────────────────────────────
  void _showPrivacyControlsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        bool cloudSync = true;
        bool researchOptIn = false;
        bool thirdPartySync = true;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                side: const BorderSide(color: AppTheme.glassBorder),
              ),
              title: Text('Privacy & Security Settings', style: context.titleMedium.copyWith(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: Text('Cloud Synchronization', style: TextStyle(color: context.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text('Back up biometric history securely to server', style: TextStyle(fontSize: 10, color: context.textMuted)),
                    value: cloudSync,
                    activeColor: AppTheme.royalBlue,
                    onChanged: (v) => setState(() => cloudSync = v),
                  ),
                  Divider(color: context.divider),
                  SwitchListTile(
                    title: Text('Anonymized Sleep Study', style: TextStyle(color: context.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text('Share metadata for circadian science research', style: TextStyle(fontSize: 10, color: context.textMuted)),
                    value: researchOptIn,
                    activeColor: AppTheme.royalBlue,
                    onChanged: (v) => setState(() => researchOptIn = v),
                  ),
                  Divider(color: context.divider),
                  SwitchListTile(
                    title: Text('Health Connect Sync', style: TextStyle(color: context.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text('Share sleep reports with Apple Health / Google Fit', style: TextStyle(fontSize: 10, color: context.textMuted)),
                    value: thirdPartySync,
                    activeColor: AppTheme.royalBlue,
                    onChanged: (v) => setState(() => thirdPartySync = v),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel', style: TextStyle(color: context.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.royalBlue),
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Privacy preferences updated.'), backgroundColor: AppTheme.success),
                    );
                  },
                  child: const Text('Apply Changes', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
