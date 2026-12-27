import 'package:inkmind_api/src/model/access_token_dto_output.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project_awaiting_close.dart';
import 'package:inkmind_api/src/model/affected_dto_output.dart';
import 'package:inkmind_api/src/model/analytics_dto_output.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_artists_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_best_source.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_journey.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_period.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_sources_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_stops_inner.dart';
import 'package:inkmind_api/src/model/analytics_dto_output_styles_inner.dart';
import 'package:inkmind_api/src/model/answer_parked_question_dto.dart';
import 'package:inkmind_api/src/model/answer_parked_question_dto_save_as_faq.dart';
import 'package:inkmind_api/src/model/appointment_dto_output.dart';
import 'package:inkmind_api/src/model/appointment_dto_output_project_balance.dart';
import 'package:inkmind_api/src/model/appointment_dto_output_project_position.dart';
import 'package:inkmind_api/src/model/appointment_moved_to_artist_dto_output.dart';
import 'package:inkmind_api/src/model/appointment_moved_to_artist_dto_output_appointment.dart';
import 'package:inkmind_api/src/model/approve_dto.dart';
import 'package:inkmind_api/src/model/approve_result_dto_output.dart';
import 'package:inkmind_api/src/model/blacklist_customer_dto.dart';
import 'package:inkmind_api/src/model/bootstrap_status_dto_output.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of1.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of10.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of11.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of12.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of13.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of2.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of3.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of4.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of5.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of6.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of7.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of8.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of9.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of_estimate.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_customer_blacklist.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_details.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_estimate.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_health_answers_inner.dart';
import 'package:inkmind_api/src/model/bot_cards_dto_output_cards_inner_reference_images_inner.dart';
import 'package:inkmind_api/src/model/bot_level_override_dto.dart';
import 'package:inkmind_api/src/model/bot_level_override_dto_output.dart';
import 'package:inkmind_api/src/model/close_session_dto.dart';
import 'package:inkmind_api/src/model/close_session_dto_payments_inner.dart';
import 'package:inkmind_api/src/model/closure_dto_output.dart';
import 'package:inkmind_api/src/model/connect_result_dto_output.dart';
import 'package:inkmind_api/src/model/connection_status_dto_output.dart';
import 'package:inkmind_api/src/model/conversation_dto_output.dart';
import 'package:inkmind_api/src/model/conversation_language_dto.dart';
import 'package:inkmind_api/src/model/conversation_language_dto_output.dart';
import 'package:inkmind_api/src/model/cost_settings_dto.dart';
import 'package:inkmind_api/src/model/cost_settings_dto_output.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_exchange_rate.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_allowances_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_daily_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_error.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_lines_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_settings.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_total.dart';
import 'package:inkmind_api/src/model/create_access_token_dto.dart';
import 'package:inkmind_api/src/model/create_appointment_dto.dart';
import 'package:inkmind_api/src/model/create_closure_dto.dart';
import 'package:inkmind_api/src/model/create_closures_batch_dto.dart';
import 'package:inkmind_api/src/model/create_closures_batch_dto_items_inner.dart';
import 'package:inkmind_api/src/model/create_customer_dto.dart';
import 'package:inkmind_api/src/model/create_staff_dto.dart';
import 'package:inkmind_api/src/model/create_staff_result_dto_output.dart';
import 'package:inkmind_api/src/model/create_staff_result_dto_output_staff.dart';
import 'package:inkmind_api/src/model/create_staff_result_dto_output_staff_work_hours_inner.dart';
import 'package:inkmind_api/src/model/create_time_block_dto.dart';
import 'package:inkmind_api/src/model/created_access_token_dto_output.dart';
import 'package:inkmind_api/src/model/customer_bot_settings_dto_output.dart';
import 'package:inkmind_api/src/model/customer_bot_settings_dto_output_bot_active_hours_inner.dart';
import 'package:inkmind_api/src/model/customer_bot_settings_dto_output_bot_texts.dart';
import 'package:inkmind_api/src/model/customer_dto_output.dart';
import 'package:inkmind_api/src/model/customer_dto_output_blacklist.dart';
import 'package:inkmind_api/src/model/customer_list_dto_output.dart';
import 'package:inkmind_api/src/model/customer_list_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/dev_reset_input_dto.dart';
import 'package:inkmind_api/src/model/dev_reset_result_dto_output.dart';
import 'package:inkmind_api/src/model/dev_tools_status_dto_output.dart';
import 'package:inkmind_api/src/model/device_dto_output.dart';
import 'package:inkmind_api/src/model/faq_dto_output.dart';
import 'package:inkmind_api/src/model/faq_dto_output_location.dart';
import 'package:inkmind_api/src/model/faq_input_dto.dart';
import 'package:inkmind_api/src/model/faq_input_dto_location.dart';
import 'package:inkmind_api/src/model/google_connection_dto_output.dart';
import 'package:inkmind_api/src/model/google_exchange_dto.dart';
import 'package:inkmind_api/src/model/google_start_dto.dart';
import 'package:inkmind_api/src/model/google_start_result_dto_output.dart';
import 'package:inkmind_api/src/model/google_sync_result_dto_output.dart';
import 'package:inkmind_api/src/model/health_dto_output.dart';
import 'package:inkmind_api/src/model/holiday_dto_output.dart';
import 'package:inkmind_api/src/model/invite_accept_dto.dart';
import 'package:inkmind_api/src/model/invite_result_dto_output.dart';
import 'package:inkmind_api/src/model/invite_verify_dto.dart';
import 'package:inkmind_api/src/model/invite_verify_result_dto_output.dart';
import 'package:inkmind_api/src/model/invite_verify_result_dto_output_staff.dart';
import 'package:inkmind_api/src/model/mark_lost_dto.dart';
import 'package:inkmind_api/src/model/message_dto_output.dart';
import 'package:inkmind_api/src/model/message_dto_output_audio.dart';
import 'package:inkmind_api/src/model/message_dto_output_quoted.dart';
import 'package:inkmind_api/src/model/messages_page_dto_output.dart';
import 'package:inkmind_api/src/model/messages_page_dto_output_messages_inner.dart';
import 'package:inkmind_api/src/model/move_appointment_to_artist_dto.dart';
import 'package:inkmind_api/src/model/move_project_to_artist_dto.dart';
import 'package:inkmind_api/src/model/moved_appointment_dto_output.dart';
import 'package:inkmind_api/src/model/notification_list_dto_output.dart';
import 'package:inkmind_api/src/model/notification_list_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/notification_selector_dto.dart';
import 'package:inkmind_api/src/model/ok_dto_output.dart';
import 'package:inkmind_api/src/model/onboarding_gap_dto_output.dart';
import 'package:inkmind_api/src/model/open_project_dto_output.dart';
import 'package:inkmind_api/src/model/parked_questions_dto_output.dart';
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner.dart';
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner_answer.dart';
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner_request.dart';
import 'package:inkmind_api/src/model/passkey_dto_output.dart';
import 'package:inkmind_api/src/model/passkey_list_dto_output.dart';
import 'package:inkmind_api/src/model/passkey_list_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/passkey_login_options_dto_output.dart';
import 'package:inkmind_api/src/model/passkey_login_options_request_dto.dart';
import 'package:inkmind_api/src/model/passkey_login_verify_dto.dart';
import 'package:inkmind_api/src/model/passkey_login_verify_dto_response.dart';
import 'package:inkmind_api/src/model/passkey_register_options_dto_output.dart';
import 'package:inkmind_api/src/model/passkey_register_verify_dto.dart';
import 'package:inkmind_api/src/model/pause_bot_dto.dart';
import 'package:inkmind_api/src/model/pending_bot_draft_dto_output.dart';
import 'package:inkmind_api/src/model/pending_bot_draft_dto_output_draft.dart';
import 'package:inkmind_api/src/model/pipeline_dto_output.dart';
import 'package:inkmind_api/src/model/pipeline_dto_output_leads_without_project_inner.dart';
import 'package:inkmind_api/src/model/policy_settings_dto_output.dart';
import 'package:inkmind_api/src/model/problem_details_dto.dart';
import 'package:inkmind_api/src/model/problem_details_dto_errors_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_attachable_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_customer.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_files.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_files_inspiration_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_files_inspiration_inner_payment.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_other_projects_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_reschedules_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_timeline_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_appointments_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_balance.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_payments_inner.dart';
import 'package:inkmind_api/src/model/project_moved_to_artist_dto_output.dart';
import 'package:inkmind_api/src/model/project_moved_to_artist_dto_output_project.dart';
import 'package:inkmind_api/src/model/project_policy_settings_dto_output.dart';
import 'package:inkmind_api/src/model/refresh_dto.dart';
import 'package:inkmind_api/src/model/register_device_dto.dart';
import 'package:inkmind_api/src/model/resolve_parked_question_dto.dart';
import 'package:inkmind_api/src/model/resume_bot_dto.dart';
import 'package:inkmind_api/src/model/seen_result_dto_output.dart';
import 'package:inkmind_api/src/model/send_bot_draft_dto.dart';
import 'package:inkmind_api/src/model/send_estimate_dto.dart';
import 'package:inkmind_api/src/model/send_message_dto.dart';
import 'package:inkmind_api/src/model/send_template_dto.dart';
import 'package:inkmind_api/src/model/session_dto_output.dart';
import 'package:inkmind_api/src/model/session_dto_output_staff.dart';
import 'package:inkmind_api/src/model/session_staff_dto_output.dart';
import 'package:inkmind_api/src/model/set_media_category_dto.dart';
import 'package:inkmind_api/src/model/setup_dto_output.dart';
import 'package:inkmind_api/src/model/setup_dto_output_steps_inner.dart';
import 'package:inkmind_api/src/model/source_links_dto_output.dart';
import 'package:inkmind_api/src/model/source_links_dto_output_links_inner.dart';
import 'package:inkmind_api/src/model/staff_dto_output.dart';
import 'package:inkmind_api/src/model/start_with_template_dto.dart';
import 'package:inkmind_api/src/model/start_with_template_result_dto_output.dart';
import 'package:inkmind_api/src/model/studio_settings_dto_output.dart';
import 'package:inkmind_api/src/model/submit_wording_dto.dart';
import 'package:inkmind_api/src/model/template_wording_dto_output.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner_original.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner_wordings_inner.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_variables_inner.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_variables_inner_example.dart';
import 'package:inkmind_api/src/model/templates_dto_output.dart';
import 'package:inkmind_api/src/model/templates_dto_output_catalog_inner.dart';
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner.dart';
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner_params_inner.dart';
import 'package:inkmind_api/src/model/test_connection_dto_output.dart';
import 'package:inkmind_api/src/model/test_push_result_dto_output.dart';
import 'package:inkmind_api/src/model/tick_result_dto_output.dart';
import 'package:inkmind_api/src/model/time_block_dto_output.dart';
import 'package:inkmind_api/src/model/unread_count_dto_output.dart';
import 'package:inkmind_api/src/model/unseen_count_dto_output.dart';
import 'package:inkmind_api/src/model/update_appointment_dto.dart';
import 'package:inkmind_api/src/model/update_closure_dto.dart';
import 'package:inkmind_api/src/model/update_closure_group_dto.dart';
import 'package:inkmind_api/src/model/update_customer_bot_settings_dto.dart';
import 'package:inkmind_api/src/model/update_customer_bot_settings_dto_bot_active_hours_inner.dart';
import 'package:inkmind_api/src/model/update_customer_bot_settings_dto_bot_texts.dart';
import 'package:inkmind_api/src/model/update_customer_dto.dart';
import 'package:inkmind_api/src/model/update_policy_settings_dto.dart';
import 'package:inkmind_api/src/model/update_project_dto.dart';
import 'package:inkmind_api/src/model/update_project_policy_settings_dto.dart';
import 'package:inkmind_api/src/model/update_staff_dto.dart';
import 'package:inkmind_api/src/model/update_staff_dto_work_hours_inner.dart';
import 'package:inkmind_api/src/model/update_studio_settings_dto.dart';
import 'package:inkmind_api/src/model/use_wording_dto.dart';
import 'package:inkmind_api/src/model/vapid_key_dto_output.dart';
import 'package:inkmind_api/src/model/waitlist_dto_output.dart';
import 'package:inkmind_api/src/model/waitlist_dto_output_entries_inner.dart';
import 'package:inkmind_api/src/model/waitlist_dto_output_entries_inner_window.dart';
import 'package:inkmind_api/src/model/whats_app_error_log_dto_output_inner.dart';
import 'package:inkmind_api/src/model/whats_app_settings_dto_output.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

  ReturnType deserialize<ReturnType, BaseType>(dynamic value, String targetType, {bool growable= true}) {
      switch (targetType) {
        case 'String':
          return '$value' as ReturnType;
        case 'int':
          return (value is int ? value : int.parse('$value')) as ReturnType;
        case 'bool':
          if (value is bool) {
            return value as ReturnType;
          }
          final valueString = '$value'.toLowerCase();
          return (valueString == 'true' || valueString == '1') as ReturnType;
        case 'double':
          return (value is double ? value : double.parse('$value')) as ReturnType;
        case 'AccessTokenDtoOutput':
          return AccessTokenDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutput':
          return ActiveProjectResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActive':
          return ActiveProjectResultDtoOutputActive.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActiveProject':
          return ActiveProjectResultDtoOutputActiveProject.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActiveProjectAwaitingClose':
          return ActiveProjectResultDtoOutputActiveProjectAwaitingClose.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AffectedDtoOutput':
          return AffectedDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutput':
          return AnalyticsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputArtistsInner':
          return AnalyticsDtoOutputArtistsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputBestSource':
          return AnalyticsDtoOutputBestSource.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputJourney':
          return AnalyticsDtoOutputJourney.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputPeriod':
          return AnalyticsDtoOutputPeriod.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputSourcesInner':
          return AnalyticsDtoOutputSourcesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputStopsInner':
          return AnalyticsDtoOutputStopsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsDtoOutputStylesInner':
          return AnalyticsDtoOutputStylesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnswerParkedQuestionDto':
          return AnswerParkedQuestionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnswerParkedQuestionDtoSaveAsFaq':
          return AnswerParkedQuestionDtoSaveAsFaq.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutput':
          return AppointmentDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutputProjectBalance':
          return AppointmentDtoOutputProjectBalance.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutputProjectPosition':
          return AppointmentDtoOutputProjectPosition.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentMovedToArtistDtoOutput':
          return AppointmentMovedToArtistDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentMovedToArtistDtoOutputAppointment':
          return AppointmentMovedToArtistDtoOutputAppointment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ApproveDto':
          return ApproveDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ApproveResultDtoOutput':
          return ApproveResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BlacklistCustomerDto':
          return BlacklistCustomerDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BootstrapStatusDtoOutput':
          return BootstrapStatusDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDto':
          return BotCardDecisionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecision':
          return BotCardDecisionDtoDecision.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf':
          return BotCardDecisionDtoDecisionOneOf.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf1':
          return BotCardDecisionDtoDecisionOneOf1.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf10':
          return BotCardDecisionDtoDecisionOneOf10.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf11':
          return BotCardDecisionDtoDecisionOneOf11.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf12':
          return BotCardDecisionDtoDecisionOneOf12.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf13':
          return BotCardDecisionDtoDecisionOneOf13.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf2':
          return BotCardDecisionDtoDecisionOneOf2.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf3':
          return BotCardDecisionDtoDecisionOneOf3.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf4':
          return BotCardDecisionDtoDecisionOneOf4.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf5':
          return BotCardDecisionDtoDecisionOneOf5.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf6':
          return BotCardDecisionDtoDecisionOneOf6.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf7':
          return BotCardDecisionDtoDecisionOneOf7.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf8':
          return BotCardDecisionDtoDecisionOneOf8.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOf9':
          return BotCardDecisionDtoDecisionOneOf9.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardDecisionDtoDecisionOneOfEstimate':
          return BotCardDecisionDtoDecisionOneOfEstimate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutput':
          return BotCardsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInner':
          return BotCardsDtoOutputCardsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInnerCustomerBlacklist':
          return BotCardsDtoOutputCardsInnerCustomerBlacklist.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInnerDetails':
          return BotCardsDtoOutputCardsInnerDetails.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInnerEstimate':
          return BotCardsDtoOutputCardsInnerEstimate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInnerHealthAnswersInner':
          return BotCardsDtoOutputCardsInnerHealthAnswersInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotCardsDtoOutputCardsInnerReferenceImagesInner':
          return BotCardsDtoOutputCardsInnerReferenceImagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotLevelOverrideDto':
          return BotLevelOverrideDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BotLevelOverrideDtoOutput':
          return BotLevelOverrideDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CloseSessionDto':
          return CloseSessionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CloseSessionDtoPaymentsInner':
          return CloseSessionDtoPaymentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClosureDtoOutput':
          return ClosureDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectResultDtoOutput':
          return ConnectResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectionStatusDtoOutput':
          return ConnectionStatusDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationDtoOutput':
          return ConversationDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationLanguageDto':
          return ConversationLanguageDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationLanguageDtoOutput':
          return ConversationLanguageDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostSettingsDto':
          return CostSettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostSettingsDtoOutput':
          return CostSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutput':
          return CostsMonthDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputExchangeRate':
          return CostsMonthDtoOutputExchangeRate.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputProvidersInner':
          return CostsMonthDtoOutputProvidersInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputProvidersInnerAllowancesInner':
          return CostsMonthDtoOutputProvidersInnerAllowancesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputProvidersInnerDailyInner':
          return CostsMonthDtoOutputProvidersInnerDailyInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputProvidersInnerError':
          return CostsMonthDtoOutputProvidersInnerError.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputProvidersInnerLinesInner':
          return CostsMonthDtoOutputProvidersInnerLinesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputSettings':
          return CostsMonthDtoOutputSettings.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CostsMonthDtoOutputTotal':
          return CostsMonthDtoOutputTotal.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateAccessTokenDto':
          return CreateAccessTokenDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateAppointmentDto':
          return CreateAppointmentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateClosureDto':
          return CreateClosureDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateClosuresBatchDto':
          return CreateClosuresBatchDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateClosuresBatchDtoItemsInner':
          return CreateClosuresBatchDtoItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateCustomerDto':
          return CreateCustomerDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateStaffDto':
          return CreateStaffDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateStaffResultDtoOutput':
          return CreateStaffResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateStaffResultDtoOutputStaff':
          return CreateStaffResultDtoOutputStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateStaffResultDtoOutputStaffWorkHoursInner':
          return CreateStaffResultDtoOutputStaffWorkHoursInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreateTimeBlockDto':
          return CreateTimeBlockDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CreatedAccessTokenDtoOutput':
          return CreatedAccessTokenDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerBotSettingsDtoOutput':
          return CustomerBotSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerBotSettingsDtoOutputBotActiveHoursInner':
          return CustomerBotSettingsDtoOutputBotActiveHoursInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerBotSettingsDtoOutputBotTexts':
          return CustomerBotSettingsDtoOutputBotTexts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerDtoOutput':
          return CustomerDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerDtoOutputBlacklist':
          return CustomerDtoOutputBlacklist.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerListDtoOutput':
          return CustomerListDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerListDtoOutputItemsInner':
          return CustomerListDtoOutputItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DevResetInputDto':
          return DevResetInputDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DevResetResultDtoOutput':
          return DevResetResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DevToolsStatusDtoOutput':
          return DevToolsStatusDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceDtoOutput':
          return DeviceDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqDtoOutput':
          return FaqDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqDtoOutputLocation':
          return FaqDtoOutputLocation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqInputDto':
          return FaqInputDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqInputDtoLocation':
          return FaqInputDtoLocation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleConnectionDtoOutput':
          return GoogleConnectionDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleExchangeDto':
          return GoogleExchangeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleStartDto':
          return GoogleStartDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleStartResultDtoOutput':
          return GoogleStartResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleSyncResultDtoOutput':
          return GoogleSyncResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HealthDtoOutput':
          return HealthDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'HolidayDtoOutput':
          return HolidayDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InviteAcceptDto':
          return InviteAcceptDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InviteResultDtoOutput':
          return InviteResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InviteVerifyDto':
          return InviteVerifyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InviteVerifyResultDtoOutput':
          return InviteVerifyResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'InviteVerifyResultDtoOutputStaff':
          return InviteVerifyResultDtoOutputStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MarkLostDto':
          return MarkLostDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageDtoOutput':
          return MessageDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageDtoOutputAudio':
          return MessageDtoOutputAudio.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageDtoOutputQuoted':
          return MessageDtoOutputQuoted.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessagesPageDtoOutput':
          return MessagesPageDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessagesPageDtoOutputMessagesInner':
          return MessagesPageDtoOutputMessagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MoveAppointmentToArtistDto':
          return MoveAppointmentToArtistDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MoveProjectToArtistDto':
          return MoveProjectToArtistDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MovedAppointmentDtoOutput':
          return MovedAppointmentDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationListDtoOutput':
          return NotificationListDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationListDtoOutputItemsInner':
          return NotificationListDtoOutputItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'NotificationSelectorDto':
          return NotificationSelectorDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OkDtoOutput':
          return OkDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OnboardingGapDtoOutput':
          return OnboardingGapDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'OpenProjectDtoOutput':
          return OpenProjectDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ParkedQuestionsDtoOutput':
          return ParkedQuestionsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ParkedQuestionsDtoOutputQuestionsInner':
          return ParkedQuestionsDtoOutputQuestionsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ParkedQuestionsDtoOutputQuestionsInnerAnswer':
          return ParkedQuestionsDtoOutputQuestionsInnerAnswer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ParkedQuestionsDtoOutputQuestionsInnerRequest':
          return ParkedQuestionsDtoOutputQuestionsInnerRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyDtoOutput':
          return PasskeyDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyListDtoOutput':
          return PasskeyListDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyListDtoOutputItemsInner':
          return PasskeyListDtoOutputItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyLoginOptionsDtoOutput':
          return PasskeyLoginOptionsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyLoginOptionsRequestDto':
          return PasskeyLoginOptionsRequestDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyLoginVerifyDto':
          return PasskeyLoginVerifyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyLoginVerifyDtoResponse':
          return PasskeyLoginVerifyDtoResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyRegisterOptionsDtoOutput':
          return PasskeyRegisterOptionsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PasskeyRegisterVerifyDto':
          return PasskeyRegisterVerifyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PauseBotDto':
          return PauseBotDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingBotDraftDtoOutput':
          return PendingBotDraftDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PendingBotDraftDtoOutputDraft':
          return PendingBotDraftDtoOutputDraft.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PipelineDtoOutput':
          return PipelineDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PipelineDtoOutputLeadsWithoutProjectInner':
          return PipelineDtoOutputLeadsWithoutProjectInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'PolicySettingsDtoOutput':
          return PolicySettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProblemDetailsDto':
          return ProblemDetailsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProblemDetailsDtoErrorsInner':
          return ProblemDetailsDtoErrorsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutput':
          return ProjectDetailsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputAttachableInner':
          return ProjectDetailsDtoOutputAttachableInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputCustomer':
          return ProjectDetailsDtoOutputCustomer.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputFiles':
          return ProjectDetailsDtoOutputFiles.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputFilesInspirationInner':
          return ProjectDetailsDtoOutputFilesInspirationInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputFilesInspirationInnerPayment':
          return ProjectDetailsDtoOutputFilesInspirationInnerPayment.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputOtherProjectsInner':
          return ProjectDetailsDtoOutputOtherProjectsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputReschedulesInner':
          return ProjectDetailsDtoOutputReschedulesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectDetailsDtoOutputTimelineInner':
          return ProjectDetailsDtoOutputTimelineInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectFinanceDtoOutput':
          return ProjectFinanceDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectFinanceDtoOutputAppointmentsInner':
          return ProjectFinanceDtoOutputAppointmentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectFinanceDtoOutputBalance':
          return ProjectFinanceDtoOutputBalance.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectFinanceDtoOutputPaymentsInner':
          return ProjectFinanceDtoOutputPaymentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectMovedToArtistDtoOutput':
          return ProjectMovedToArtistDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectMovedToArtistDtoOutputProject':
          return ProjectMovedToArtistDtoOutputProject.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ProjectPolicySettingsDtoOutput':
          return ProjectPolicySettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshDto':
          return RefreshDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegisterDeviceDto':
          return RegisterDeviceDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResolveParkedQuestionDto':
          return ResolveParkedQuestionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResumeBotDto':
          return ResumeBotDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SeenResultDtoOutput':
          return SeenResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendBotDraftDto':
          return SendBotDraftDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendEstimateDto':
          return SendEstimateDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendMessageDto':
          return SendMessageDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendTemplateDto':
          return SendTemplateDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionDtoOutput':
          return SessionDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionDtoOutputStaff':
          return SessionDtoOutputStaff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SessionStaffDtoOutput':
          return SessionStaffDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SetMediaCategoryDto':
          return SetMediaCategoryDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SetupDtoOutput':
          return SetupDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SetupDtoOutputStepsInner':
          return SetupDtoOutputStepsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SourceLinksDtoOutput':
          return SourceLinksDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SourceLinksDtoOutputLinksInner':
          return SourceLinksDtoOutputLinksInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StaffDtoOutput':
          return StaffDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StartWithTemplateDto':
          return StartWithTemplateDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StartWithTemplateResultDtoOutput':
          return StartWithTemplateResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StudioSettingsDtoOutput':
          return StudioSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SubmitWordingDto':
          return SubmitWordingDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingDtoOutput':
          return TemplateWordingDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutput':
          return TemplateWordingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInner':
          return TemplateWordingsDtoOutputTemplatesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInnerLanguagesInner':
          return TemplateWordingsDtoOutputTemplatesInnerLanguagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal':
          return TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner':
          return TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInnerVariablesInner':
          return TemplateWordingsDtoOutputTemplatesInnerVariablesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample':
          return TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutput':
          return TemplatesDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutputCatalogInner':
          return TemplatesDtoOutputCatalogInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutputTemplatesInner':
          return TemplatesDtoOutputTemplatesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutputTemplatesInnerParamsInner':
          return TemplatesDtoOutputTemplatesInnerParamsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TestConnectionDtoOutput':
          return TestConnectionDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TestPushResultDtoOutput':
          return TestPushResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TickResultDtoOutput':
          return TickResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TimeBlockDtoOutput':
          return TimeBlockDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UnreadCountDtoOutput':
          return UnreadCountDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UnseenCountDtoOutput':
          return UnseenCountDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateAppointmentDto':
          return UpdateAppointmentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateClosureDto':
          return UpdateClosureDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateClosureGroupDto':
          return UpdateClosureGroupDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateCustomerBotSettingsDto':
          return UpdateCustomerBotSettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateCustomerBotSettingsDtoBotActiveHoursInner':
          return UpdateCustomerBotSettingsDtoBotActiveHoursInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateCustomerBotSettingsDtoBotTexts':
          return UpdateCustomerBotSettingsDtoBotTexts.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateCustomerDto':
          return UpdateCustomerDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdatePolicySettingsDto':
          return UpdatePolicySettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateProjectDto':
          return UpdateProjectDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateProjectPolicySettingsDto':
          return UpdateProjectPolicySettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateStaffDto':
          return UpdateStaffDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateStaffDtoWorkHoursInner':
          return UpdateStaffDtoWorkHoursInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateStudioSettingsDto':
          return UpdateStudioSettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UseWordingDto':
          return UseWordingDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'VapidKeyDtoOutput':
          return VapidKeyDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistDtoOutput':
          return WaitlistDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistDtoOutputEntriesInner':
          return WaitlistDtoOutputEntriesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WaitlistDtoOutputEntriesInnerWindow':
          return WaitlistDtoOutputEntriesInnerWindow.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WhatsAppErrorLogDtoOutputInner':
          return WhatsAppErrorLogDtoOutputInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'WhatsAppSettingsDtoOutput':
          return WhatsAppSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        default:
          RegExpMatch? match;

          if (value is List && (match = _regList.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toList(growable: growable) as ReturnType;
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
            targetType = match![1]!; // ignore: parameter_assignments
            return value
              .map<BaseType>((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable))
              .toSet() as ReturnType;
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
            targetType = match![1]!.trim(); // ignore: parameter_assignments
            return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map((dynamic v) => deserialize<BaseType, BaseType>(v, targetType, growable: growable)),
            ) as ReturnType;
          }
          break;
    }
    throw Exception('Cannot deserialize');
  }