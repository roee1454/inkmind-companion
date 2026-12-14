//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:inkmind_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:inkmind_api/src/model/problem_details_dto.dart';

class EventsApi {

  final Dio _dio;

  const EventsApi(this._dio);

  /// Live change stream (Server-Sent Events)
  /// Send the Bearer token in the Authorization header (browser EventSource cannot; use a fetch-based client). Each event is named by its type and carries ids only: &#x60;message.created {conversationId, messageId}&#x60;, &#x60;message.updated {conversationId, messageId}&#x60;, &#x60;conversation.updated {conversationId}&#x60;, &#x60;appointment.updated {appointmentId}&#x60;, &#x60;notification.created {notificationId}&#x60;, &#x60;notification.changed&#x60;, &#x60;customer.updated {customerId}&#x60;, &#x60;staff.updated {staffId}&#x60;, and &#x60;data.changed {table}&#x60; for any database write (the table name, such as &#x60;payments&#x60;, &#x60;projects&#x60;, &#x60;settings&#x60;; cascades included), so a screen can refetch without a dedicated event. A &#x60;heartbeat&#x60; event arrives every 25 seconds. After a reconnect, refetch what is on screen: events are not replayed.
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> eventsControllerStream({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/v1/events';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

}
