import 'package:inkmind_api/src/model/active_agent_policies_dto_output.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_cancellation.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_deposit.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_health_declaration.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_iron_rules.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project_awaiting_close.dart';
import 'package:inkmind_api/src/model/active_project_result_dto_output_active_project.dart';
import 'package:inkmind_api/src/model/affected_dto_output.dart';
import 'package:inkmind_api/src/model/ai_settings_dto_output.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_artists_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_funnel_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_health.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_popular_styles_inner.dart';
import 'package:inkmind_api/src/model/analytics_summary_dto_output_source_breakdown_inner.dart';
import 'package:inkmind_api/src/model/appointment_dto_output.dart';
import 'package:inkmind_api/src/model/appointment_dto_output_project_balance.dart';
import 'package:inkmind_api/src/model/appointment_dto_output_project_position.dart';
import 'package:inkmind_api/src/model/appointment_summary_result_dto_output.dart';
import 'package:inkmind_api/src/model/appointment_summary_result_dto_output_summary.dart';
import 'package:inkmind_api/src/model/bootstrap_dto.dart';
import 'package:inkmind_api/src/model/bootstrap_status_dto_output.dart';
import 'package:inkmind_api/src/model/checklist_dto_output.dart';
import 'package:inkmind_api/src/model/checklist_dto_output_items_value.dart';
import 'package:inkmind_api/src/model/close_session_dto.dart';
import 'package:inkmind_api/src/model/close_session_dto_payments_inner.dart';
import 'package:inkmind_api/src/model/closure_dto_output.dart';
import 'package:inkmind_api/src/model/code_request_dto.dart';
import 'package:inkmind_api/src/model/code_requested_dto_output.dart';
import 'package:inkmind_api/src/model/code_verify_dto.dart';
import 'package:inkmind_api/src/model/confirm_cancellation_dto.dart';
import 'package:inkmind_api/src/model/connect_result_dto_output.dart';
import 'package:inkmind_api/src/model/connection_status_dto_output.dart';
import 'package:inkmind_api/src/model/conversation_dto_output.dart';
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
import 'package:inkmind_api/src/model/customer_dto_output.dart';
import 'package:inkmind_api/src/model/customer_list_dto_output.dart';
import 'package:inkmind_api/src/model/customer_list_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/customer_overview_dto_output.dart';
import 'package:inkmind_api/src/model/customer_overview_dto_output_payments_inner.dart';
import 'package:inkmind_api/src/model/customer_overview_dto_output_totals.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of1.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of2.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of3.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_blockers_inner_one_of_appointments_inner.dart';
import 'package:inkmind_api/src/model/delete_impact_result_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/delete_result_dto_output.dart';
import 'package:inkmind_api/src/model/delete_target_dto.dart';
import 'package:inkmind_api/src/model/device_dto_output.dart';
import 'package:inkmind_api/src/model/edit_mcp_action_dto.dart';
import 'package:inkmind_api/src/model/faq_dto_output.dart';
import 'package:inkmind_api/src/model/faq_input_dto.dart';
import 'package:inkmind_api/src/model/google_connection_dto_output.dart';
import 'package:inkmind_api/src/model/google_sync_result_dto_output.dart';
import 'package:inkmind_api/src/model/health_dto_output.dart';
import 'package:inkmind_api/src/model/holiday_dto_output.dart';
import 'package:inkmind_api/src/model/invite_accept_dto.dart';
import 'package:inkmind_api/src/model/invite_result_dto_output.dart';
import 'package:inkmind_api/src/model/invite_verify_dto.dart';
import 'package:inkmind_api/src/model/invite_verify_result_dto_output.dart';
import 'package:inkmind_api/src/model/invite_verify_result_dto_output_staff.dart';
import 'package:inkmind_api/src/model/lead_dto_output.dart';
import 'package:inkmind_api/src/model/mark_lost_dto.dart';
import 'package:inkmind_api/src/model/mcp_action_dto_output.dart';
import 'package:inkmind_api/src/model/mcp_action_dto_output_diff.dart';
import 'package:inkmind_api/src/model/mcp_action_dto_output_diff_rows_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_actions_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_conversation.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_messages_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_messages_inner_tool_calls_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_dto_output.dart';
import 'package:inkmind_api/src/model/message_dto_output.dart';
import 'package:inkmind_api/src/model/messages_page_dto_output.dart';
import 'package:inkmind_api/src/model/messages_page_dto_output_messages_inner.dart';
import 'package:inkmind_api/src/model/moved_appointment_dto_output.dart';
import 'package:inkmind_api/src/model/notification_list_dto_output.dart';
import 'package:inkmind_api/src/model/notification_list_dto_output_items_inner.dart';
import 'package:inkmind_api/src/model/notification_selector_dto.dart';
import 'package:inkmind_api/src/model/ok_dto_output.dart';
import 'package:inkmind_api/src/model/onboarding_gap_dto_output.dart';
import 'package:inkmind_api/src/model/open_project_dto_output.dart';
import 'package:inkmind_api/src/model/pending_actions_count_dto_output.dart';
import 'package:inkmind_api/src/model/pipeline_dto_output.dart';
import 'package:inkmind_api/src/model/pipeline_dto_output_leads_without_project_inner.dart';
import 'package:inkmind_api/src/model/policy_settings_dto_output.dart';
import 'package:inkmind_api/src/model/problem_details_dto.dart';
import 'package:inkmind_api/src/model/problem_details_dto_errors_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_attachable_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_customer.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_other_projects_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_reschedules_inner.dart';
import 'package:inkmind_api/src/model/project_details_dto_output_timeline_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_appointments_inner.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_balance.dart';
import 'package:inkmind_api/src/model/project_finance_dto_output_payments_inner.dart';
import 'package:inkmind_api/src/model/project_policy_settings_dto_output.dart';
import 'package:inkmind_api/src/model/refresh_dto.dart';
import 'package:inkmind_api/src/model/register_device_dto.dart';
import 'package:inkmind_api/src/model/resume_bot_dto.dart';
import 'package:inkmind_api/src/model/seen_result_dto_output.dart';
import 'package:inkmind_api/src/model/send_mcp_message_dto.dart';
import 'package:inkmind_api/src/model/send_mcp_message_result_dto_output.dart';
import 'package:inkmind_api/src/model/send_message_dto.dart';
import 'package:inkmind_api/src/model/send_message_dto_media_data.dart';
import 'package:inkmind_api/src/model/send_price_quote_dto.dart';
import 'package:inkmind_api/src/model/send_template_dto.dart';
import 'package:inkmind_api/src/model/session_dto_output.dart';
import 'package:inkmind_api/src/model/session_dto_output_staff.dart';
import 'package:inkmind_api/src/model/session_staff_dto_output.dart';
import 'package:inkmind_api/src/model/set_media_category_dto.dart';
import 'package:inkmind_api/src/model/staff_dto_output.dart';
import 'package:inkmind_api/src/model/start_with_template_dto.dart';
import 'package:inkmind_api/src/model/start_with_template_result_dto_output.dart';
import 'package:inkmind_api/src/model/studio_settings_dto_output.dart';
import 'package:inkmind_api/src/model/templates_dto_output.dart';
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner.dart';
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner_params_inner.dart';
import 'package:inkmind_api/src/model/test_ai_connection_dto.dart';
import 'package:inkmind_api/src/model/test_ai_connection_result_dto_output.dart';
import 'package:inkmind_api/src/model/test_connection_dto_output.dart';
import 'package:inkmind_api/src/model/test_push_result_dto_output.dart';
import 'package:inkmind_api/src/model/tick_result_dto_output.dart';
import 'package:inkmind_api/src/model/time_block_dto_output.dart';
import 'package:inkmind_api/src/model/unread_count_dto_output.dart';
import 'package:inkmind_api/src/model/unseen_count_dto_output.dart';
import 'package:inkmind_api/src/model/update_ai_settings_dto.dart';
import 'package:inkmind_api/src/model/update_appointment_dto.dart';
import 'package:inkmind_api/src/model/update_closure_dto.dart';
import 'package:inkmind_api/src/model/update_closure_group_dto.dart';
import 'package:inkmind_api/src/model/update_customer_dto.dart';
import 'package:inkmind_api/src/model/update_policy_settings_dto.dart';
import 'package:inkmind_api/src/model/update_project_dto.dart';
import 'package:inkmind_api/src/model/update_project_policy_settings_dto.dart';
import 'package:inkmind_api/src/model/update_staff_dto.dart';
import 'package:inkmind_api/src/model/update_staff_dto_work_hours_inner.dart';
import 'package:inkmind_api/src/model/update_studio_settings_dto.dart';
import 'package:inkmind_api/src/model/vapid_key_dto_output.dart';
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
        case 'ActiveAgentPoliciesDtoOutput':
          return ActiveAgentPoliciesDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveAgentPoliciesDtoOutputCancellation':
          return ActiveAgentPoliciesDtoOutputCancellation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveAgentPoliciesDtoOutputDeposit':
          return ActiveAgentPoliciesDtoOutputDeposit.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveAgentPoliciesDtoOutputHealthDeclaration':
          return ActiveAgentPoliciesDtoOutputHealthDeclaration.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveAgentPoliciesDtoOutputIronRules':
          return ActiveAgentPoliciesDtoOutputIronRules.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutput':
          return ActiveProjectResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActive':
          return ActiveProjectResultDtoOutputActive.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActiveProjectAwaitingClose':
          return ActiveProjectResultDtoOutputActiveProjectAwaitingClose.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ActiveProjectResultDtoOutputActiveProject':
          return ActiveProjectResultDtoOutputActiveProject.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AffectedDtoOutput':
          return AffectedDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AiSettingsDtoOutput':
          return AiSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutput':
          return AnalyticsSummaryDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutputArtistsInner':
          return AnalyticsSummaryDtoOutputArtistsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutputFunnelInner':
          return AnalyticsSummaryDtoOutputFunnelInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutputHealth':
          return AnalyticsSummaryDtoOutputHealth.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutputPopularStylesInner':
          return AnalyticsSummaryDtoOutputPopularStylesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AnalyticsSummaryDtoOutputSourceBreakdownInner':
          return AnalyticsSummaryDtoOutputSourceBreakdownInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutput':
          return AppointmentDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutputProjectBalance':
          return AppointmentDtoOutputProjectBalance.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentDtoOutputProjectPosition':
          return AppointmentDtoOutputProjectPosition.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentSummaryResultDtoOutput':
          return AppointmentSummaryResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'AppointmentSummaryResultDtoOutputSummary':
          return AppointmentSummaryResultDtoOutputSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BootstrapDto':
          return BootstrapDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'BootstrapStatusDtoOutput':
          return BootstrapStatusDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChecklistDtoOutput':
          return ChecklistDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ChecklistDtoOutputItemsValue':
          return ChecklistDtoOutputItemsValue.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CloseSessionDto':
          return CloseSessionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CloseSessionDtoPaymentsInner':
          return CloseSessionDtoPaymentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ClosureDtoOutput':
          return ClosureDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CodeRequestDto':
          return CodeRequestDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CodeRequestedDtoOutput':
          return CodeRequestedDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CodeVerifyDto':
          return CodeVerifyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConfirmCancellationDto':
          return ConfirmCancellationDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectResultDtoOutput':
          return ConnectResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConnectionStatusDtoOutput':
          return ConnectionStatusDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ConversationDtoOutput':
          return ConversationDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'CustomerDtoOutput':
          return CustomerDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerListDtoOutput':
          return CustomerListDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerListDtoOutputItemsInner':
          return CustomerListDtoOutputItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerOverviewDtoOutput':
          return CustomerOverviewDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerOverviewDtoOutputPaymentsInner':
          return CustomerOverviewDtoOutputPaymentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'CustomerOverviewDtoOutputTotals':
          return CustomerOverviewDtoOutputTotals.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutput':
          return DeleteImpactResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInner':
          return DeleteImpactResultDtoOutputBlockersInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInnerOneOf':
          return DeleteImpactResultDtoOutputBlockersInnerOneOf.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInnerOneOf1':
          return DeleteImpactResultDtoOutputBlockersInnerOneOf1.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInnerOneOf2':
          return DeleteImpactResultDtoOutputBlockersInnerOneOf2.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInnerOneOf3':
          return DeleteImpactResultDtoOutputBlockersInnerOneOf3.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner':
          return DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteImpactResultDtoOutputItemsInner':
          return DeleteImpactResultDtoOutputItemsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteResultDtoOutput':
          return DeleteResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeleteTargetDto':
          return DeleteTargetDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'DeviceDtoOutput':
          return DeviceDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'EditMcpActionDto':
          return EditMcpActionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqDtoOutput':
          return FaqDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'FaqInputDto':
          return FaqInputDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'GoogleConnectionDtoOutput':
          return GoogleConnectionDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'LeadDtoOutput':
          return LeadDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MarkLostDto':
          return MarkLostDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpActionDtoOutput':
          return McpActionDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpActionDtoOutputDiff':
          return McpActionDtoOutputDiff.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpActionDtoOutputDiffRowsInner':
          return McpActionDtoOutputDiffRowsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDetailDtoOutput':
          return McpConversationDetailDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDetailDtoOutputActionsInner':
          return McpConversationDetailDtoOutputActionsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDetailDtoOutputConversation':
          return McpConversationDetailDtoOutputConversation.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDetailDtoOutputMessagesInner':
          return McpConversationDetailDtoOutputMessagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDetailDtoOutputMessagesInnerToolCallsInner':
          return McpConversationDetailDtoOutputMessagesInnerToolCallsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'McpConversationDtoOutput':
          return McpConversationDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessageDtoOutput':
          return MessageDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessagesPageDtoOutput':
          return MessagesPageDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'MessagesPageDtoOutputMessagesInner':
          return MessagesPageDtoOutputMessagesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'PendingActionsCountDtoOutput':
          return PendingActionsCountDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'ProjectPolicySettingsDtoOutput':
          return ProjectPolicySettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RefreshDto':
          return RefreshDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'RegisterDeviceDto':
          return RegisterDeviceDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'ResumeBotDto':
          return ResumeBotDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SeenResultDtoOutput':
          return SeenResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendMcpMessageDto':
          return SendMcpMessageDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendMcpMessageResultDtoOutput':
          return SendMcpMessageResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendMessageDto':
          return SendMessageDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendMessageDtoMediaData':
          return SendMessageDtoMediaData.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'SendPriceQuoteDto':
          return SendPriceQuoteDto.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'StaffDtoOutput':
          return StaffDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StartWithTemplateDto':
          return StartWithTemplateDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StartWithTemplateResultDtoOutput':
          return StartWithTemplateResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'StudioSettingsDtoOutput':
          return StudioSettingsDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutput':
          return TemplatesDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutputTemplatesInner':
          return TemplatesDtoOutputTemplatesInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TemplatesDtoOutputTemplatesInnerParamsInner':
          return TemplatesDtoOutputTemplatesInnerParamsInner.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TestAiConnectionDto':
          return TestAiConnectionDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'TestAiConnectionResultDtoOutput':
          return TestAiConnectionResultDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'UpdateAiSettingsDto':
          return UpdateAiSettingsDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateAppointmentDto':
          return UpdateAppointmentDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateClosureDto':
          return UpdateClosureDto.fromJson(value as Map<String, dynamic>) as ReturnType;
        case 'UpdateClosureGroupDto':
          return UpdateClosureGroupDto.fromJson(value as Map<String, dynamic>) as ReturnType;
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
        case 'VapidKeyDtoOutput':
          return VapidKeyDtoOutput.fromJson(value as Map<String, dynamic>) as ReturnType;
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