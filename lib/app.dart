import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_language.dart';
import 'core/app_theme.dart';
import 'data/auth_controller.dart';
import 'data/clinic_repository.dart';
import 'features/appointments/appointments_screen.dart';
import 'features/clinic/clinic_screen.dart';
import 'features/home/home_screen.dart';
import 'features/services/services_screen.dart';
import 'features/doctor/doctor_dashboard_screen.dart';

class DrMustafaApp extends StatefulWidget {
  const DrMustafaApp({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.demoMode,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final bool demoMode;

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
            demoMode: widget.demoMode,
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
    required this.demoMode,
    required this.language,
    required this.onLanguageChanged,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final bool demoMode;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<ClinicShell> createState() => _ClinicShellState();
}

class _ClinicShellState extends State<ClinicShell> {
  int _selectedIndex = 0;

  bool get isArabic => widget.language.isArabic;

  List<String> get _labels => isArabic
      ? ['الرئيسية', 'الخدمات', 'المواعيد', 'العيادة']
      : ['Home', 'Services', 'Appointments', 'Clinic'];

  List<Widget> get _pages => [
    HomeScreen(
      auth: widget.auth,
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onBookAppointment: () => setState(() => _selectedIndex = 2),
      onViewServices: () => setState(() => _selectedIndex = 1),
    ),
    ServicesScreen(
      clinicRepository: widget.clinicRepository,
      language: widget.language,
      onBookAppointment: () => setState(() => _selectedIndex = 2),
    ),
    AppointmentsScreen(
      auth: widget.auth,
      clinicRepository: widget.clinicRepository,
      language: widget.language,
    ),
    ClinicScreen(
      auth: widget.auth,
      clinicRepository: widget.clinicRepository,
      language: widget.language,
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
                const _BrandMark(size: 34),
                const SizedBox(width: 10),
                Text(isArabic ? 'د. مصطفى' : 'Dr Mustafa'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => widget.onLanguageChanged(
                  isArabic ? AppLanguage.english : AppLanguage.arabic,
                ),
                child: Text(isArabic ? 'EN' : 'عربي'),
              ),
            ],
          ),
          body: Column(
            children: [
              if (widget.demoMode) const _DemoNotice(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 900) {
                      return Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: (index) =>
                                setState(() => _selectedIndex = index),
                            labelType: NavigationRailLabelType.all,
                            destinations: _railDestinations,
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(child: pages[_selectedIndex]),
                        ],
                      );
                    }
                    return pages[_selectedIndex];
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: LayoutBuilder(
            builder: (context, constraints) {
              if (MediaQuery.sizeOf(context).width >= 900) {
                return const SizedBox.shrink();
              }
              return NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) =>
                    setState(() => _selectedIndex = index),
                destinations: _destinations,
              );
            },
          ),
        );
      },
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
      Icons.medical_services_outlined,
      Icons.calendar_month_outlined,
      Icons.location_on_outlined,
    ];
    final List<IconData> selectedIcons = [
      Icons.home_rounded,
      Icons.medical_services,
      Icons.calendar_month,
      Icons.location_on,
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

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        'assets/images/doctor_mustafa_icon_source.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: AppColors.navy,
          alignment: Alignment.center,
          child: const Icon(Icons.medical_services, color: AppColors.turquoise),
        ),
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.navy,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Text(
        Directionality.of(context) == TextDirection.rtl
            ? 'نسخة تجريبية — لا تُرسل بيانات إلى Firebase'
            : 'Demo build — no information is sent to Firebase',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.white, fontSize: 12),
      ),
    );
  }
}
