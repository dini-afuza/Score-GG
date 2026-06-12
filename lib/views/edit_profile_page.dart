import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

/// Model data profil yang dibagikan antara ProfilePage dan EditProfilePage
class ProfileData {
  String name;
  String email;
  String phone;
  String location;
  String username;
  String bio;

  ProfileData({
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    required this.username,
    required this.bio,
  });

  // Kunci SharedPreferences
  static const String _kName     = 'profile_name';
  static const String _kEmail    = 'profile_email';
  static const String _kPhone    = 'profile_phone';
  static const String _kLocation = 'profile_location';
  static const String _kUsername = 'profile_username';
  static const String _kBio      = 'profile_bio';

  /// Nilai default (pertama kali buka aplikasi)
  static ProfileData get defaults => ProfileData(
        name: 'Muhammad Dini Afuza',
        email: 'dini.afuza@score.gg',
        phone: '+62 812-3456-7890',
        location: 'Bandung, Indonesia',
        username: 'dini_afuza',
        bio: 'Esports enthusiast & analyst. MLBB | Valorant | PUBG Mobile.',
      );

  /// Baca data dari SharedPreferences
  static Future<ProfileData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final def = ProfileData.defaults;
    return ProfileData(
      name:     prefs.getString(_kName)     ?? def.name,
      email:    prefs.getString(_kEmail)    ?? def.email,
      phone:    prefs.getString(_kPhone)    ?? def.phone,
      location: prefs.getString(_kLocation) ?? def.location,
      username: prefs.getString(_kUsername) ?? def.username,
      bio:      prefs.getString(_kBio)      ?? def.bio,
    );
  }

  /// Simpan data ke SharedPreferences
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName,     name);
    await prefs.setString(_kEmail,    email);
    await prefs.setString(_kPhone,    phone);
    await prefs.setString(_kLocation, location);
    await prefs.setString(_kUsername, username);
    await prefs.setString(_kBio,      bio);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HALAMAN EDIT PROFIL
// ─────────────────────────────────────────────────────────────────────────────
class EditProfilePage extends StatefulWidget {
  final ProfileData initialData;

  const EditProfilePage({super.key, required this.initialData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  bool _hasChanges = false;

  // Controllers form
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _usernameCtrl;
  late TextEditingController _bioCtrl;

  // Animasi
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    _nameCtrl     = TextEditingController(text: d.name);
    _emailCtrl    = TextEditingController(text: d.email);
    _phoneCtrl    = TextEditingController(text: d.phone);
    _locationCtrl = TextEditingController(text: d.location);
    _usernameCtrl = TextEditingController(text: d.username);
    _bioCtrl      = TextEditingController(text: d.bio);

    // Deteksi perubahan
    for (final ctrl in [
      _nameCtrl, _emailCtrl, _phoneCtrl,
      _locationCtrl, _usernameCtrl, _bioCtrl,
    ]) {
      ctrl.addListener(_onChanged);
    }

    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  void _onChanged() {
    final d = widget.initialData;
    final changed = _nameCtrl.text     != d.name     ||
                    _emailCtrl.text    != d.email    ||
                    _phoneCtrl.text    != d.phone    ||
                    _locationCtrl.text != d.location ||
                    _usernameCtrl.text != d.username ||
                    _bioCtrl.text      != d.bio;
    if (changed != _hasChanges) setState(() => _hasChanges = changed);
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameCtrl, _emailCtrl, _phoneCtrl,
      _locationCtrl, _usernameCtrl, _bioCtrl,
    ]) {
      ctrl.dispose();
    }
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(String currentLang) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final updated = ProfileData(
      name:     _nameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      phone:    _phoneCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      bio:      _bioCtrl.text.trim(),
    );
    await updated.save();

    if (!mounted) return;
    setState(() => _isSaving = false);

    final msg = AppTranslations.translate(currentLang, 'profile_saved');

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Text(msg),
      ]),
      backgroundColor: Colors.green.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));

    // Kembalikan data yang sudah diperbarui ke ProfilePage
    Navigator.pop(context, updated);
  }

  Future<bool> _confirmDiscard(String currentLang) async {
    if (!_hasChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = themeNotifier.value == ThemeMode.dark;
        final bg = isDark ? const Color(0xFF1A1F2E) : Colors.white;
        final tc = isDark ? Colors.white : const Color(0xFF1A1D24);
        return AlertDialog(
          backgroundColor: bg,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            AppTranslations.translate(currentLang, 'discard_changes_title'),
            style: TextStyle(color: tc, fontWeight: FontWeight.bold),
          ),
          content: Text(
            AppTranslations.translate(currentLang, 'discard_changes_body'),
            style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                AppTranslations.translate(currentLang, 'keep_editing'),
                style: const TextStyle(color: Colors.deepOrangeAccent),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                AppTranslations.translate(currentLang, 'discard'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            final isDark = currentTheme == ThemeMode.dark;
            final bgColor =
                isDark ? const Color(0xFF0B0E14) : const Color(0xFFF4F6F9);
            final cardColor =
                isDark ? const Color(0xFF151922) : Colors.white;
            final textColor =
                isDark ? Colors.white : const Color(0xFF1A1D24);
            final subTextColor =
                isDark ? Colors.grey[400]! : const Color(0xFF6C727F);
            final borderColor =
                isDark ? Colors.white12 : Colors.grey.shade300;
            final inputFillColor =
                isDark ? const Color(0xFF1C2333) : const Color(0xFFF8F9FC);

            final title = AppTranslations.translate(currentLang, 'edit_profile');
            final saveLabel = AppTranslations.translate(currentLang, 'save_changes');

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) async {
                if (didPop) return;
                final shouldPop = await _confirmDiscard(currentLang);
                if (shouldPop && context.mounted) Navigator.pop(context);
              },
              child: Scaffold(
                backgroundColor: bgColor,
                appBar: AppBar(
                  backgroundColor: bgColor,
                  elevation: 0,
                  iconTheme: IconThemeData(color: textColor),
                  title: Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  actions: [
                    // Tombol Simpan di AppBar
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: AnimatedOpacity(
                        opacity: _hasChanges ? 1.0 : 0.4,
                        duration: const Duration(milliseconds: 200),
                        child: TextButton(
                          onPressed:
                              _hasChanges ? () => _save(currentLang) : null,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.deepOrangeAccent,
                          ),
                          child: Text(
                            saveLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                body: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── AVATAR ──────────────────────────────────
                            _buildAvatarSection(isDark, currentLang),
                            const SizedBox(height: 24),

                            // ── SEKSI: INFO DASAR ────────────────────────
                            _buildSectionHeader(
                              AppTranslations.translate(currentLang, 'basic_info'),
                            ),
                            const SizedBox(height: 10),
                            _buildFormCard(
                              cardColor: cardColor,
                              children: [
                                _buildField(
                                  ctrl: _nameCtrl,
                                  icon: Icons.person_outline,
                                  label: AppTranslations.translate(currentLang, 'full_name'),
                                  hint: 'Muhammad Dini Afuza',
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return AppTranslations.translate(currentLang, 'error_name_empty');
                                    }
                                    return null;
                                  },
                                ),
                                _buildDivider(borderColor),
                                _buildField(
                                  ctrl: _usernameCtrl,
                                  icon: Icons.alternate_email,
                                  label: AppTranslations.translate(currentLang, 'username'),
                                  hint: 'dini_afuza',
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return AppTranslations.translate(currentLang, 'error_username_empty');
                                    }
                                    if (v.contains(' ')) {
                                      return AppTranslations.translate(currentLang, 'error_username_spaces');
                                    }
                                    return null;
                                  },
                                ),
                                _buildDivider(borderColor),
                                _buildField(
                                  ctrl: _bioCtrl,
                                  icon: Icons.info_outline,
                                  label: AppTranslations.translate(currentLang, 'bio'),
                                  hint: AppTranslations.translate(currentLang, 'tell_about_yourself'),
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                  maxLines: 3,
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // ── SEKSI: KONTAK ────────────────────────────
                            _buildSectionHeader(
                              AppTranslations.translate(currentLang, 'contact'),
                            ),
                            const SizedBox(height: 10),
                            _buildFormCard(
                              cardColor: cardColor,
                              children: [
                                _buildField(
                                  ctrl: _emailCtrl,
                                  icon: Icons.email_outlined,
                                  label: AppTranslations.translate(currentLang, 'email'),
                                  hint: 'user@score.gg',
                                  keyboardType: TextInputType.emailAddress,
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return AppTranslations.translate(currentLang, 'error_email_empty_profile');
                                    }
                                    if (!v.contains('@')) {
                                      return AppTranslations.translate(currentLang, 'error_email_invalid_profile');
                                    }
                                    return null;
                                  },
                                ),
                                _buildDivider(borderColor),
                                _buildField(
                                  ctrl: _phoneCtrl,
                                  icon: Icons.phone_outlined,
                                  label: AppTranslations.translate(currentLang, 'phone_number'),
                                  hint: '+62 812-XXXX-XXXX',
                                  keyboardType: TextInputType.phone,
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                ),
                                _buildDivider(borderColor),
                                _buildField(
                                  ctrl: _locationCtrl,
                                  icon: Icons.location_on_outlined,
                                  label: AppTranslations.translate(currentLang, 'location'),
                                  hint: 'Bandung, Indonesia',
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  fillColor: inputFillColor,
                                  borderColor: borderColor,
                                  isDark: isDark,
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),

                            // ── TOMBOL SIMPAN UTAMA ──────────────────────
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _hasChanges
                                      ? Colors.deepOrangeAccent
                                      : Colors.grey.shade500,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  elevation: _hasChanges ? 4 : 0,
                                  shadowColor: Colors.deepOrangeAccent
                                      .withValues(alpha: 0.4),
                                ),
                                onPressed: _hasChanges
                                    ? () => _save(currentLang)
                                    : null,
                                icon: _isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.save_rounded,
                                        color: Colors.white, size: 20),
                                label: Text(
                                  _isSaving
                                      ? AppTranslations.translate(currentLang, 'saving')
                                      : saveLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Avatar Section ──────────────────────────────────────────────────────────
  Widget _buildAvatarSection(bool isDark, String currentLang) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFFFF8533)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrangeAccent.withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: 2,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              // Tombol kamera
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(AppTranslations.translate(currentLang, 'photo_upload_coming_soon')),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    backgroundColor: Colors.deepOrangeAccent,
                    margin: const EdgeInsets.all(16),
                  ));
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF0B0E14)
                          : const Color(0xFFF4F6F9),
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            AppTranslations.translate(currentLang, 'change_profile_photo'),
            style: const TextStyle(
              color: Colors.deepOrangeAccent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Header ──────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.deepOrangeAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ── Form Card Container ─────────────────────────────────────────────────────
  Widget _buildFormCard({
    required Color cardColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  // ── Divider tipis antar field ───────────────────────────────────────────────
  Widget _buildDivider(Color borderColor) {
    return Divider(height: 1, color: borderColor, indent: 16, endIndent: 16);
  }

  // ── Field tunggal ───────────────────────────────────────────────────────────
  Widget _buildField({
    required TextEditingController ctrl,
    required IconData icon,
    required String label,
    required String hint,
    required Color textColor,
    required Color subTextColor,
    required Color fillColor,
    required Color borderColor,
    required bool isDark,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        crossAxisAlignment:
            maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 14 : 0),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.deepOrangeAccent, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: ctrl,
              keyboardType: keyboardType,
              maxLines: maxLines,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              validator: validator,
              decoration: InputDecoration(
                labelText: label,
                labelStyle:
                    TextStyle(color: subTextColor, fontSize: 12),
                hintText: hint,
                hintStyle: TextStyle(
                    color: subTextColor.withValues(alpha: 0.5), fontSize: 13),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.deepOrangeAccent.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                errorBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
                ),
                focusedErrorBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
                ),
                errorStyle: const TextStyle(
                    color: Colors.redAccent, fontSize: 11),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
