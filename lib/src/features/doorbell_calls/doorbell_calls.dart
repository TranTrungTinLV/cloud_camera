/// Doorbell Calls Feature
///
/// This feature provides doorbell call functionality including:
/// - Receiving incoming doorbell calls via MQTT
/// - Answering, declining, and hanging up calls
/// - Push notification handling
/// - Full screen incoming call UI
/// - Active call UI with live video
///
/// Usage:
/// 1. Wrap your app with DoorbellProvider:
/// ```dart
/// DoorbellProvider(
///   child: MaterialApp(...),
/// )
/// ```
///
/// 2. Or use DoorbellService directly:
/// ```dart
/// final service = DoorbellService();
/// service.initialize(context);
/// ```

// Domain
export 'domain/entities/doorbell_call.dart';

// Data
export 'data/models/doorbell_call_model.dart';
export 'data/datasources/doorbell_remote_datasource.dart';

// Presentation - BLoC
export 'presentation/bloc/doorbell_bloc.dart';
export 'presentation/bloc/doorbell_event.dart';
export 'presentation/bloc/doorbell_state.dart';

// Presentation - Service
export 'presentation/doorbell_service.dart';

// Presentation - Views
export 'presentation/views/incoming_call_screen.dart';
export 'presentation/views/active_call_screen.dart';

// Presentation - Widgets
export 'presentation/widgets/call_action_button.dart';
