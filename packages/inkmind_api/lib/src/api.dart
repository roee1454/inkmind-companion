//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:inkmind_api/src/auth/api_key_auth.dart';
import 'package:inkmind_api/src/auth/basic_auth.dart';
import 'package:inkmind_api/src/auth/bearer_auth.dart';
import 'package:inkmind_api/src/auth/oauth.dart';
import 'package:inkmind_api/src/api/analytics_api.dart';
import 'package:inkmind_api/src/api/appointments_api.dart';
import 'package:inkmind_api/src/api/assistant_api.dart';
import 'package:inkmind_api/src/api/auth_api.dart';
import 'package:inkmind_api/src/api/closures_api.dart';
import 'package:inkmind_api/src/api/conversation_actions_api.dart';
import 'package:inkmind_api/src/api/conversations_api.dart';
import 'package:inkmind_api/src/api/customers_api.dart';
import 'package:inkmind_api/src/api/database_api.dart';
import 'package:inkmind_api/src/api/devices_api.dart';
import 'package:inkmind_api/src/api/events_api.dart';
import 'package:inkmind_api/src/api/faq_api.dart';
import 'package:inkmind_api/src/api/google_calendar_api.dart';
import 'package:inkmind_api/src/api/health_api.dart';
import 'package:inkmind_api/src/api/leads_api.dart';
import 'package:inkmind_api/src/api/lifecycle_api.dart';
import 'package:inkmind_api/src/api/notifications_api.dart';
import 'package:inkmind_api/src/api/onboarding_api.dart';
import 'package:inkmind_api/src/api/payments_api.dart';
import 'package:inkmind_api/src/api/projects_api.dart';
import 'package:inkmind_api/src/api/settings_api.dart';
import 'package:inkmind_api/src/api/staff_api.dart';
import 'package:inkmind_api/src/api/time_blocks_api.dart';
import 'package:inkmind_api/src/api/webhooks_api.dart';
import 'package:inkmind_api/src/api/whatsapp_api.dart';

class InkmindApi {
  static const String basePath = r'http://localhost:3000';

  final Dio dio;
  InkmindApi({
    Dio? dio,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  })  : 
        this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens[name] = token;
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens[name] = token;
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys[name] = apiKey;
    }
  }

  /// Get AnalyticsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AnalyticsApi getAnalyticsApi() {
    return AnalyticsApi(dio);
  }

  /// Get AppointmentsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AppointmentsApi getAppointmentsApi() {
    return AppointmentsApi(dio);
  }

  /// Get AssistantApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AssistantApi getAssistantApi() {
    return AssistantApi(dio);
  }

  /// Get AuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthApi getAuthApi() {
    return AuthApi(dio);
  }

  /// Get ClosuresApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ClosuresApi getClosuresApi() {
    return ClosuresApi(dio);
  }

  /// Get ConversationActionsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ConversationActionsApi getConversationActionsApi() {
    return ConversationActionsApi(dio);
  }

  /// Get ConversationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ConversationsApi getConversationsApi() {
    return ConversationsApi(dio);
  }

  /// Get CustomersApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomersApi getCustomersApi() {
    return CustomersApi(dio);
  }

  /// Get DatabaseApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DatabaseApi getDatabaseApi() {
    return DatabaseApi(dio);
  }

  /// Get DevicesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DevicesApi getDevicesApi() {
    return DevicesApi(dio);
  }

  /// Get EventsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  EventsApi getEventsApi() {
    return EventsApi(dio);
  }

  /// Get FaqApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  FaqApi getFaqApi() {
    return FaqApi(dio);
  }

  /// Get GoogleCalendarApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  GoogleCalendarApi getGoogleCalendarApi() {
    return GoogleCalendarApi(dio);
  }

  /// Get HealthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  HealthApi getHealthApi() {
    return HealthApi(dio);
  }

  /// Get LeadsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  LeadsApi getLeadsApi() {
    return LeadsApi(dio);
  }

  /// Get LifecycleApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  LifecycleApi getLifecycleApi() {
    return LifecycleApi(dio);
  }

  /// Get NotificationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  NotificationsApi getNotificationsApi() {
    return NotificationsApi(dio);
  }

  /// Get OnboardingApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  OnboardingApi getOnboardingApi() {
    return OnboardingApi(dio);
  }

  /// Get PaymentsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  PaymentsApi getPaymentsApi() {
    return PaymentsApi(dio);
  }

  /// Get ProjectsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ProjectsApi getProjectsApi() {
    return ProjectsApi(dio);
  }

  /// Get SettingsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SettingsApi getSettingsApi() {
    return SettingsApi(dio);
  }

  /// Get StaffApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  StaffApi getStaffApi() {
    return StaffApi(dio);
  }

  /// Get TimeBlocksApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  TimeBlocksApi getTimeBlocksApi() {
    return TimeBlocksApi(dio);
  }

  /// Get WebhooksApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  WebhooksApi getWebhooksApi() {
    return WebhooksApi(dio);
  }

  /// Get WhatsappApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  WhatsappApi getWhatsappApi() {
    return WhatsappApi(dio);
  }
}
