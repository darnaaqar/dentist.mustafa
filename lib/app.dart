import 'package:material_ui/material_ui.dart';

import 'core/app_language.dart';
import 'core/app_theme.dart';
import 'data/auth_controller.dart';
import 'data/clinic_repository.dart';
import 'features/appointments/appointments_screen.dart';
import 'features/clinic/about_us_screen.dart';
import 'features/clinic/contact_screen.dart';
import 'features/clinic/location_screen.dart';
import 'features/home/home_screen.dart';
import 'features/services/services_screen.dart';
import 'features/doctor/doctor_dashboard_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shared/dental_illustrations.dart';

class DrMustafaApp extends StatefulWidget {
  const DrMustafaApp({
    super.key,
    required this.auth,
    required this.clinicRepository,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;

  @override
  State<DrMustafaApp> createState() => _DrMustafaAppState();
}

class _DrMustafaAppState extends State<DrMustafaApp> {
  final ValueNotifier<AppLanguage> _language = ValueNotifier<AppLanguage>(
    AppLanguage.arabic,
  );

  @override
  void dispose() {
    _language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: _language,
      builder: (context, language, _) {
        return MaterialApp(
          title: 'Dr Mustafa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: language.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: ClinicShell(
            auth: widget.auth,
            clinicRepository: widget.clinicRepository,
            language: language,
            onLanguageChanged: (next) => _language.value = next,
          ),
        );
      },
    );
  }
}

class ClinicShell extends StatefulWidget {
  const ClinicShell({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
    required this.onLanguageChanged,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<ClinicShell> createState() => _ClinicShellState();
}

class _ClinicShellState extends State<ClinicShell> {
  int _selectedIndex = 0;
  bool _showAppointments = false;
  final Set<String> _favoriteIds = {};

  void _select(int index) => setState(() {
    _showAppointments = false;
    _selectedIndex = index;
  });

  void _openAppointments() => setState(() => _showAppointments = true);

  void _toggleFavorite(String id) => setState(() {
    if (!_favoriteIds.add(id)) _favoriteIds.remove(id);
  });

  bool get isArabic => widget.language.isArabic;

  List<String> get _labels => isArabic
      ? ['الرئيسية', 'المفضلة', 'الخدمات', 'الإشعارات', 'الإعدادات']
      : ['Home', 'Favorites', 'Services', 'Notifications', 'Settings'];

  List<Widget> get _pages => [
    HomeScreen(
      auth: widget.auth,
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onBookAppointment: _openAppointments,
      onViewServices: () => _select(2),
      onAboutUs: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AboutUsScreen(
            clinicRepository: widget.clinicRepository,
            language: widget.language,
          ),
        ),
      ),
      onContact: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ContactScreen(
            clinicRepository: widget.clinicRepository,
            language: widget.language,
          ),
        ),
      ),
      onLocation: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LocationScreen(
            clinicRepository: widget.clinicRepository,
            language: widget.language,
          ),
        ),
      ),
    ),
    ServicesScreen(
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onBookAppointment: _openAppointments,
      favoriteIds: _favoriteIds,
      onToggleFavorite: _toggleFavorite,
      favoritesOnly: true,
    ),
    ServicesScreen(
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onBookAppointment: _openAppointments,
      favoriteIds: _favoriteIds,
      onToggleFavorite: _toggleFavorite,
    ),
    Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isArabic
              ? 'الإشعارات غير متاحة بعد'
              : 'Notifications are not available yet',
          textAlign: TextAlign.center,
        ),
      ),
    ),
    SettingsScreen(
      auth: widget.auth,
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onLanguageChanged: (next) => widget.onLanguageChanged(next),
      onOpenDoctorDashboard: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DoctorDashboardScreen(
            auth: widget.auth,
            clinicRepository: widget.clinicRepository,
            language: widget.language,
          ),
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.auth,
      builder: (context, _) {
        final List<Widget> pages = _pages;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const DentalToothMark(size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isArabic ? 'د. مصطفى' : 'Dr Mustafa Alrefaie',
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        isArabic ? 'الرفاعي · عيادة الأسنان' : 'Dental Clinic',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () => widget.onLanguageChanged(
                  isArabic ? AppLanguage.english : AppLanguage.arabic,
                ),
                icon: const Icon(Icons.language),
                label: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text('عربي'), Text(' | '), Text('EN')],
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          children: [
                            NavigationRail(
                              selectedIndex: _selectedIndex,
                              onDestinationSelected: (index) => _select(index),
                              labelType: NavigationRailLabelType.all,
                              destinations: _railDestinations,
                            ),
                            const VerticalDivider(width: 1),
                            Expanded(child: _transitionPage(pages)),
                          ],
                        );
                      }
                      return _transitionPage(pages);
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: LayoutBuilder(
            builder: (context, constraints) {
              if (MediaQuery.sizeOf(context).width >= 900) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: NavigationBar(
                  selectedIndex: _selectedIndex,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: _select,
                  destinations: _destinations,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _transitionPage(List<Widget> pages) {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey<String>(
          _showAppointments ? 'appointments' : 'tab-$_selectedIndex',
        ),
        child: _showAppointments
            ? AppointmentsScreen(
                auth: widget.auth,
                clinicRepository: widget.clinicRepository,
                language: widget.language,
              )
            : pages[_selectedIndex],
      ),
    );
  }

  List<NavigationRailDestination> get _railDestinations => [
    for (int index = 0; index < _destinations.length; index++)
      NavigationRailDestination(
        icon: _destinations[index].icon,
        selectedIcon: _destinations[index].selectedIcon,
        label: Text(_labels[index]),
      ),
  ];

  List<NavigationDestination> get _destinations {
    final List<IconData> icons = [
      Icons.home_outlined,
      Icons.star_border,
      Icons.favorite_border,
      Icons.notifications_none,
      Icons.settings_outlined,
    ];
    final List<IconData> selectedIcons = [
      Icons.home_rounded,
      Icons.star,
      Icons.favorite,
      Icons.notifications,
      Icons.settings,
    ];
    return [
      for (int index = 0; index < _labels.length; index++)
        NavigationDestination(
          icon: Icon(icons[index]),
          selectedIcon: Icon(selectedIcons[index]),
          label: _labels[index],
        ),
    ];
  }
}
