import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/blocs/app_initialization_bloc.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/widgets/background/banner_background.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeAuthScr extends StatefulWidget {
  const WelcomeAuthScr({super.key});

  @override
  State<WelcomeAuthScr> createState() => _WelcomeAuthScrState();
}

class _WelcomeAuthScrState extends State<WelcomeAuthScr> with WidgetsBindingObserver {
  late AppInitializationBloc _appInitializationBloc;
  late AuthBloc _authBloc;
  bool? _isFirstLaunch;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appInitializationBloc = sl<AppInitializationBloc>();
    _authBloc = sl<AuthBloc>();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final firstLaunch = await getItem(KeyStorage.firstLaunch);

    if (firstLaunch == null || firstLaunch.isEmpty) {
      await setItem(KeyStorage.firstLaunch, 'false');
      setState(() => _isFirstLaunch = true);
    } else {
      _authBloc.add(AutoLoginRequested());
      setState(() => _isFirstLaunch = false);
    }
  }

  @override
  void dispose() {
    _appInitializationBloc.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('📲 App resumed → kiểm tra lại phiên');
      _authBloc.add(AutoLoginRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return BlocProvider.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AutoLoginSuccess) {
            Navigator.of(context).pushReplacementNamed('/bottomNavigation');
          } else if (state is AutoLoginFailure) {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        },
        child:
            _isFirstLaunch == null
                ? const Scaffold(body: Center(child: CircularProgressIndicator()))
                : _isFirstLaunch!
                ? _buildWelcomeScreen(localizations!)
                : const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
    );
  }

  Widget _buildWelcomeScreen(S localizations) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4DC),
      body: SafeArea(
        child: BannerBackground(
          child: Column(
            children: [
              CustomBottom(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                title: localizations.login,
                vertical: 20,
              ),
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/register');
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 80.w),
                  child: Text(
                    localizations.register,
                    style: GoogleFonts.inter(fontSize: 16.sp, color: AppTheme.lightTextColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
