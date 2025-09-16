import 'package:flutter/material.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/services/auth_service.dart';
import '../../auth/auth.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _soundEffects = true;
  bool _autoPlay = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(themeProvider.getText('settings')),
            centerTitle: true,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sección de Apariencia
                _buildSectionHeader(
                  'Apariencia',
                  Icons.palette_outlined,
                  context,
                ),
                SizedBox(height: 12),
                _buildSettingsCard([
                  _buildToggleSetting(
                    themeProvider.getText('dark_mode'),
                    'Cambiar entre tema claro y oscuro',
                    Icons.dark_mode_outlined,
                    themeProvider.isDarkMode,
                    (value) {
                      themeProvider.toggleTheme();
                    },
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Sección de Idioma
                _buildSectionHeader('Idioma', Icons.language_outlined, context),
                SizedBox(height: 12),
                _buildSettingsCard([
                  _buildDropdownSetting(
                    themeProvider.getText('language'),
                    'Idioma de la aplicación',
                    Icons.language_outlined,
                    _getLanguageDisplayName(themeProvider.language),
                    ['Español', 'English', 'Français'],
                    (value) {
                      String langCode = _getLanguageCode(value!);
                      themeProvider.setLanguage(langCode);
                    },
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Sección de Sonido
                _buildSectionHeader(
                  'Sonido',
                  Icons.volume_up_outlined,
                  context,
                ),
                SizedBox(height: 12),
                _buildSettingsCard([
                  _buildToggleSetting(
                    themeProvider.getText('notifications'),
                    'Recibir recordatorios de práctica',
                    Icons.notifications_outlined,
                    _notifications,
                    (value) {
                      setState(() {
                        _notifications = value;
                      });
                    },
                    context,
                  ),
                  Divider(color: Theme.of(context).dividerColor),
                  _buildToggleSetting(
                    themeProvider.getText('sound_effects'),
                    'Sonidos en juegos y actividades',
                    Icons.music_note_outlined,
                    _soundEffects,
                    (value) {
                      setState(() {
                        _soundEffects = value;
                      });
                    },
                    context,
                  ),
                  Divider(color: Theme.of(context).dividerColor),
                  _buildToggleSetting(
                    'Reproducción Automática',
                    'Continuar automáticamente',
                    Icons.play_circle_outlined,
                    _autoPlay,
                    (value) {
                      setState(() {
                        _autoPlay = value;
                      });
                    },
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Sección de Cuenta
                _buildSectionHeader('Cuenta', Icons.person_outline, context),
                SizedBox(height: 12),
                _buildSettingsCard([
                  _buildActionSetting(
                    'Perfil',
                    'Editar información personal',
                    Icons.edit_outlined,
                    () => _showFeatureDialog('Perfil'),
                    context,
                  ),
                  Divider(color: Theme.of(context).dividerColor),
                  _buildActionSetting(
                    'Progreso',
                    'Ver estadísticas de aprendizaje',
                    Icons.bar_chart_outlined,
                    () => _showFeatureDialog('Progreso'),
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Sección de Ayuda
                _buildSectionHeader(
                  'Ayuda y Soporte',
                  Icons.help_outline,
                  context,
                ),
                SizedBox(height: 12),
                _buildSettingsCard([
                  _buildActionSetting(
                    'Tutorial',
                    'Aprender a usar la aplicación',
                    Icons.play_lesson_outlined,
                    () => _showFeatureDialog('Tutorial'),
                    context,
                  ),
                  Divider(color: Theme.of(context).dividerColor),
                  _buildActionSetting(
                    'Contacto',
                    'Obtener ayuda y soporte',
                    Icons.contact_support_outlined,
                    () => _showFeatureDialog('Contacto'),
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Información de la App
                _buildSettingsCard([
                  _buildInfoSetting(
                    themeProvider.getText('version'),
                    'LIRA v1.0.0',
                    Icons.info_outline,
                    context,
                  ),
                ], context),
                SizedBox(height: 24),

                // Cerrar Sesión
                _buildSettingsCard([
                  _buildActionSetting(
                    themeProvider.getText('logout'),
                    'Salir de la aplicación',
                    Icons.logout_outlined,
                    () => _showLogoutDialog(),
                    context,
                    isDestructive: true,
                  ),
                ], context),
                SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getLanguageDisplayName(String code) {
    switch (code) {
      case 'es':
        return 'Español';
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      default:
        return 'Español';
    }
  }

  String _getLanguageCode(String displayName) {
    switch (displayName) {
      case 'Español':
        return 'es';
      case 'English':
        return 'en';
      case 'Français':
        return 'fr';
      default:
        return 'es';
    }
  }

  Widget _buildSectionHeader(
    String title,
    IconData icon,
    BuildContext context,
  ) {
    return Row(
      children: [
        Icon(icon, color: Colors.orange.shade400, size: 20),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(List<Widget> children, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleSetting(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.orange.shade400, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.orange.shade400,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownSetting(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    Function(String?) onChanged,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.orange.shade400, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            onChanged: onChanged,
            underline: SizedBox(),
            items:
                options.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSetting(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
    BuildContext context, {
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    isDestructive ? Colors.red.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color:
                    isDestructive
                        ? Colors.red.shade400
                        : Colors.orange.shade400,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color:
                          isDestructive
                              ? Colors.red.shade400
                              : Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Theme.of(
                context,
              ).textTheme.bodyMedium?.color?.withOpacity(0.5),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSetting(
    String title,
    String subtitle,
    IconData icon,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).brightness == Brightness.light
                      ? Colors.grey.shade100
                      : Colors.grey.shade700,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).textTheme.bodyMedium?.color,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFeatureDialog(String feature) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.settings_outlined, color: Colors.orange.shade400),
              SizedBox(width: 8),
              Text(
                feature,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                themeProvider.getText('coming_soon'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Esta funcionalidad estará disponible en futuras actualizaciones.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                themeProvider.getText('understand'),
                style: TextStyle(
                  color: Colors.orange.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.logout_outlined, color: Colors.red.shade400),
              SizedBox(width: 8),
              Text(
                themeProvider.getText('logout'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '¿Estás seguro que quieres cerrar sesión?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Tendrás que iniciar sesión nuevamente para acceder a tu cuenta.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancelar',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                // Cerrar diálogo
                Navigator.pop(context);

                // Limpiar datos del usuario
                await AuthService.logout();

                // Navegar al login y limpiar todo el stack
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (route) => false,
                );
              },
              child: Text(
                themeProvider.getText('logout'),
                style: TextStyle(
                  color: Colors.red.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
