import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/widgets/alert/custom_top_alert.dart';
import 'package:flutter/material.dart';

void handleError(BuildContext context, String errorMessage) {
  final displayMessage = mapErrorToDisplayMessage(context, errorMessage);
  TopAlertManager.showError(context, displayMessage ?? "");
}

String? mapErrorToDisplayMessage(BuildContext context, String errorMessage) {
  final s = S.of(context);
  return switch (true) {
    // ✅ Xử lý lỗi kết nối chung (khi không có error code cụ thể)
    _ when errorMessage == "connection_error" => s?.unknown_connection_error,
    _ when errorMessage.contains("Incorrect account ID or password") => s?.user_password_incorrect,
    _ when errorMessage.contains("Tài khoản hoặc mật khẩu sai") => s?.user_password_incorrect,


    _ when errorMessage.contains("Sai địa chỉ email") => s?.wrong_email,
    _ when errorMessage.contains("User already exists") => s?.user_exists,
    _ when errorMessage.contains("User Not exist") => s?.user_not_found,
    _ when errorMessage.contains("Please try again in 30 minutes") => s?.system_busy_30min,
    _ when errorMessage.contains("Wrong OTP code") => s?.wrong_otp_code,

    // ===== BLUETOOTH PAIRING ERROR CODES (phải đặt trước P2P errors) =====
    // WiFi connection errors (1-6)
    _ when errorMessage == "ble_error_1" => s?.ble_err_invalid_packet ?? "Định dạng gói tin thiết bị nhận không đúng",
    _ when errorMessage == "ble_error_2" => s?.ble_err_router_not_found ?? "Không tìm thấy router",
    _ when errorMessage == "ble_error_3" => s?.ble_err_wrong_wifi_password ?? "Sai mật khẩu WiFi",
    _ when errorMessage == "ble_error_4" => s?.ble_err_router_connect_failed ?? "Không thể kết nối router",
    _ when errorMessage == "ble_error_5" => s?.ble_err_dhcp_failed ?? "Không lấy được IP từ DHCP",
    _ when errorMessage == "ble_error_6" => s?.ble_err_cloud_connect_failed ?? "Không thể kết nối cloud",
    // Bluetooth pairing errors (100-119)
    _ when errorMessage == "ble_error_100" => s?.ble_err_user_canceled ?? "Người dùng hủy ghép đôi",
    _ when errorMessage == "ble_error_101" => s?.ble_err_connection ?? "Lỗi kết nối Bluetooth",
    _ when errorMessage == "ble_error_102" => s?.ble_err_scan ?? "Lỗi scan Bluetooth",
    _ when errorMessage == "ble_error_103" => s?.ble_err_channel_open_failed ?? "Không thể mở kênh Bluetooth",
    _ when errorMessage == "ble_error_104" => s?.ble_err_device_info_failed ?? "Không query được thông tin thiết bị",
    _ when errorMessage == "ble_error_105" => s?.ble_err_pairing_failed ?? "Ghép đôi qua Bluetooth thất bại",
    _ when errorMessage == "ble_error_106" => s?.ble_err_pairing_timeout ?? "Hết thời gian ghép đôi",
    _ when errorMessage == "ble_error_107" => s?.ble_err_wifi_info_send_failed ?? "Không gửi được thông tin WiFi",
    _ when errorMessage == "ble_error_108" => s?.ble_err_token_expired ?? "Token hết hạn",
    _ when errorMessage == "ble_error_109" => s?.ble_err_encryption_key_failed ?? "Không query được encryption key",
    _ when errorMessage == "ble_error_110" => s?.ble_err_device_not_exist ?? "Thiết bị không tồn tại",
    _ when errorMessage == "ble_error_111" => s?.ble_err_cloud_register_failed ?? "Đăng ký thiết bị trên cloud thất bại",
    _ when errorMessage == "ble_error_112" => s?.ble_err_cloud_activate_failed ?? "Kích hoạt thiết bị trên cloud thất bại",
    _ when errorMessage == "ble_error_113" => s?.ble_err_device_already_bound ?? "Thiết bị đã được bind",
    _ when errorMessage == "ble_error_114" => s?.ble_err_connection_closed ?? "Kết nối bị đóng thủ công",
    _ when errorMessage == "ble_error_115" => s?.ble_err_cloud_device_info_failed ?? "Không query được thông tin thiết bị từ cloud",
    _ when errorMessage == "ble_error_116" => s?.ble_err_device_pairing_other_mode ?? "Thiết bị đang pairing ở mode khác",
    _ when errorMessage == "ble_error_117" => s?.ble_err_ota_failed ?? "OTA update thất bại",
    _ when errorMessage == "ble_error_118" => s?.ble_err_ota_timeout ?? "OTA update timeout",
    _ when errorMessage == "ble_error_119" => s?.ble_err_invalid_wifi_params ?? "Tham số WiFi không hợp lệ",
    // Multi-mode activator errors (207001-207021)
    _ when errorMessage == "ble_error_207001" => s?.ble_err_service_not_supported ?? "Bluetooth service không được hỗ trợ",
    _ when errorMessage == "ble_error_207002" => s?.ble_err_invalid_home_id ?? "HomeId không hợp lệ",
    _ when errorMessage == "ble_error_207003" => s?.ble_err_missing_params ?? "Thiếu tham số đầu vào",
    _ when errorMessage == "ble_error_207004" => s?.ble_err_invalid_timeout ?? "Timeout không hợp lệ",
    _ when errorMessage == "ble_error_207005" => s?.ble_err_device_type_not_supported ?? "Loại thiết bị không được hỗ trợ",
    _ when errorMessage == "ble_error_207006" => s?.ble_err_device_pairing_in_progress ?? "Thiết bị đang trong quá trình pairing",
    _ when errorMessage == "ble_error_207007" => s?.ble_err_pairing_timeout ?? "Pairing timeout",
    _ when errorMessage == "ble_error_207008" => s?.ble_err_token_expired ?? "Token hết hạn",
    _ when errorMessage == "ble_error_207017" => s?.ble_err_router_not_found ?? "Không tìm thấy router",
    _ when errorMessage == "ble_error_207018" => s?.ble_err_wrong_wifi_password ?? "Sai mật khẩu WiFi",
    _ when errorMessage == "ble_error_207019" => s?.ble_err_router_connect_failed ?? "Không thể kết nối router",
    _ when errorMessage == "ble_error_207020" => s?.ble_err_dhcp_failed ?? "DHCP thất bại",
    _ when errorMessage == "ble_error_207021" => s?.ble_err_cloud_connect_failed ?? "Không thể kết nối cloud",

    _ when errorMessage.contains("The device closes the connection.") || errorMessage.contains("-12") =>
      s?.p2p_err_device_closed,

    // ===== P2P SDK ERROR DESCRIPTIONS =====
    _ when errorMessage.contains("A connection timeout error has occurred") || errorMessage.contains("-3") =>
      s?.p2p_err_connection_timeout,
    _ when errorMessage.contains("The parameter is invalid") || errorMessage.contains("-5") => s?.p2p_err_invalid_param,
    _ when errorMessage.contains("The session is invalid") || errorMessage.contains("-11") =>
      s?.p2p_err_session_invalid,
    _ when errorMessage.contains("A timeout has occurred") || errorMessage.contains("-10003") => s?.p2p_err_timeout,
    _ when errorMessage.contains("The P2P connection was canceled") || errorMessage.contains("-10004") =>
      s?.p2p_err_connection_canceled,
    _ when errorMessage.contains("The device was offline") || errorMessage.contains("-10006") =>
      s?.p2p_err_device_offline,
    _ when errorMessage.contains("The user canceled the operation") || errorMessage.contains("-10007") =>
      s?.p2p_err_user_canceled,
    _ when errorMessage.contains("A common device error has occurred") || errorMessage.contains("-10008") =>
      s?.p2p_err_common_device_error,
    _ when errorMessage.contains("The command is invalid") || errorMessage.contains("-2001") =>
      s?.p2p_err_command_invalid,
    _ when errorMessage.contains("The parameter is invalid") || errorMessage.contains("-2002") =>
      s?.p2p_err_param_invalid,
    _ when errorMessage.contains("The data is invalid") || errorMessage.contains("-2003") => s?.p2p_err_data_invalid,
    _
        when errorMessage.contains(
              "The cloud-stored video playback task in the starting state is interrupted by the Stop operation",
            ) ||
            errorMessage.contains("-20004") =>
      s?.p2p_err_cloud_playback_interrupted,
    _ when errorMessage.contains("The operation is not allowed") || errorMessage.contains("-20005") =>
      s?.p2p_err_operation_not_allowed,
    _
        when errorMessage.contains("The current SDK version does not support the specified protocol") ||
            errorMessage.contains("-20006") =>
      s?.p2p_err_protocol_not_supported,
    _ when errorMessage.contains("The device service is busy") || errorMessage.contains("-20007") =>
      s?.p2p_err_device_busy,
    _ when errorMessage.contains("The device closes the connection") || errorMessage.contains("-12") =>
      s?.p2p_err_device_closed,
    _ when errorMessage.contains("The session was closed") || errorMessage.contains("-13") => s?.p2p_err_session_closed,
    _ when errorMessage.contains("The listener is interrupted") || errorMessage.contains("-16") =>
      s?.p2p_err_interrupted,
    _ when errorMessage.contains("The connection is interrupted") || errorMessage.contains("-19") =>
      s?.p2p_err_interrupted,
    _
        when errorMessage.contains("The number of sessions has reached the upper limit") ||
            errorMessage.contains("-23") =>
      s?.p2p_err_session_limit,
    _ when errorMessage.contains("The preconnection is invalid") || errorMessage.contains("-24") =>
      s?.p2p_err_preconn_invalid,
    _ when errorMessage.contains("The system has run out of memory") || errorMessage.contains("-29") =>
      s?.p2p_err_no_memory,
    _
        when errorMessage.contains("A timeout error has occurred while getting the token") ||
            errorMessage.contains("-33") =>
      s?.p2p_err_token_timeout,
    _ when errorMessage.contains("DTLS handshake timed out") || errorMessage.contains("-38") => s?.p2p_err_dtls_timeout,
    _ when errorMessage.contains("The peer did not respond") || errorMessage.contains("-39") =>
      s?.p2p_err_peer_no_response,
    _
        when errorMessage.contains("The number of preconnections has reached its limit.") ||
            errorMessage.contains("-40") =>
      s?.p2p_err_preconn_limit,
    _ when errorMessage.contains("TCP relay socket connect failed") || errorMessage.contains("-52") =>
      s?.p2p_err_tcp_relay_connect_failed,
    _ when errorMessage.contains("TCP relay socket connect to the peer failed.") || errorMessage.contains("-53") =>
      s?.p2p_err_tcp_relay_peer_failed,
    _ when errorMessage.contains("The token has expired") || errorMessage.contains("-55") => s?.p2p_err_token_expired,
    _ when errorMessage.contains("The token does not match") || errorMessage.contains("-56") =>
      s?.p2p_err_token_mismatch,
    _ when errorMessage.contains("Token verification failed") || errorMessage.contains("-57") =>
      s?.p2p_err_token_verify_failed,
    _ when errorMessage.contains("The MQTT message sending failed") || errorMessage.contains("-58") =>
      s?.p2p_err_mqtt_send_failed,
    _ when errorMessage.contains("Subscribing to MQTT topic failed") || errorMessage.contains("-61") =>
      s?.p2p_err_mqtt_sub_failed,
    _
        when errorMessage.contains("The MQTT command sending failed") ||
            errorMessage.contains("-62") ||
            errorMessage.contains("-63") ||
            errorMessage.contains("-64") ||
            errorMessage.contains("-65") =>
      s?.p2p_err_mqtt_command_failed,
    _
        when errorMessage.contains("The device runs in privacy mode and the requested session is closed") ||
            errorMessage.contains("-102") =>
      s?.p2p_err_privacy_mode_session_closed,
    _
        when errorMessage.contains("Failed to create a data sending thread. The requested session is closed") ||
            errorMessage.contains("3") ||
            errorMessage.contains("-103") =>
      s?.p2p_err_data_thread_failed,
    _
        when errorMessage.contains(
              "The maximum number of sessions has been reached. The requested session is closed",
            ) ||
            errorMessage.contains("4") ||
            errorMessage.contains("-104") =>
      s?.p2p_err_session_limit_closed,
    _
        when errorMessage.contains(
              "The authentication failed. The requested session is closed. Reconnection is recommended",
            ) ||
            errorMessage.contains("-105") =>
      s?.p2p_err_auth_session_closed,
    _
        when errorMessage.contains("The session is closed as expected. The return value of") ||
            errorMessage.contains("-106") =>
      s?.p2p_err_session_closed_expected,
    _
        when errorMessage.contains(
              "A zombie session that cannot be terminated or rolled back has occurred due to a malfunction or deadlock. The session is closed forcibly",
            ) ||
            errorMessage.contains("-108") =>
      s?.p2p_err_zombie_forced_close,
    _
        when errorMessage.contains("You have called the open API to manually close a session") ||
            errorMessage.contains("-109") =>
      s?.p2p_err_manual_close,
    _
        when errorMessage.contains("Failed to request application resources.") ||
            errorMessage.contains("-114") ||
            errorMessage.contains("14") =>
      s?.p2p_err_request_resource_failed,
    _
        when errorMessage.contains("The parameters of the method are invalid") ||
            errorMessage.contains("-1010") ||
            errorMessage.contains("-1310") =>
      s?.p2p_err_method_param_invalid,
    _
        when errorMessage.contains("Failed to call the API method") ||
            errorMessage.contains("-1011") ||
            errorMessage.contains("-1311") =>
      s?.p2p_err_api_method_failed,
    _
        when errorMessage.contains("The device information is empty") ||
            errorMessage.contains("-1020") ||
            errorMessage.contains("-1350") =>
      s?.p2p_err_device_info_empty,
    _ when errorMessage.contains("P2pType is not supported") || errorMessage.contains("-1021") =>
      s?.p2p_err_type_not_supported,
    _ when errorMessage.contains("The SDK dependency is not available") || errorMessage.contains("-1025") =>
      s?.p2p_err_dependency_missing,
    // !
    _ when errorMessage.contains("Failed o create a P2P connection") || errorMessage.contains("-1031") =>
      s?.p2p_err_create_failed,
    _
        when errorMessage.contains("Failed to query the file directory") ||
            errorMessage.contains("-1040") ||
            errorMessage.contains("-1041") =>
      s?.p2p_err_query_directory_failed,
    _
        when errorMessage.contains("Failed to upload the file") ||
            errorMessage.contains("-1050") ||
            errorMessage.contains("-1051") =>
      s?.p2p_err_upload_failed,
    _
        when errorMessage.contains("Failed to download the file") ||
            errorMessage.contains("-1060") ||
            errorMessage.contains("-1050") =>
      s?.p2p_err_download_failed,
    _ when errorMessage.contains("The device is not in the playback state") || errorMessage.contains("-30002") =>
      s?.p2p_err_not_playback_state,
    _ when errorMessage.contains("Failed to set the playback speed") || errorMessage.contains("-30003") =>
      s?.p2p_err_set_speed_failed,
    _ when errorMessage.contains("The device is not in the cloud-stored video playback state") =>
      s?.p2p_err_not_cloud_playback,
    _ when errorMessage.contains("Failed to delete playback data") || errorMessage.contains("-30005") =>
      s?.p2p_err_delete_playback_failed,
    _
        when errorMessage.contains(
              "The duration of the video clips to be downloaded for playback exceeds the upper limit or is 0",
            ) ||
            errorMessage.contains("-30006") =>
      s?.p2p_err_invalid_duration,
    _ when errorMessage.contains("Playback images can only be .jpg files") || errorMessage.contains("-30007") =>
      s?.p2p_err_jpg_only,
    _
        when errorMessage.contains("A status error has occurred while downloading video clips for playback") ||
            errorMessage.contains("-30008") =>
      s?.p2p_err_status_error,
    _ when errorMessage.contains("A curl connection error has occurred") || errorMessage.contains("-30010") =>
      s?.p2p_err_curl_error,
    _ when errorMessage.contains("No records found for the current status") || errorMessage.contains("-30011") =>
      s?.p2p_err_no_records,
    _
        when errorMessage.contains("The specified audio and video parameters are incorrect") ||
            errorMessage.contains("-30012") =>
      s?.p2p_err_invalid_av_params,
    _ when errorMessage.contains("Failed to write to the MP4 file header") || errorMessage.contains("-30013") =>
      s?.p2p_err_mp4_header_failed,
    _ when errorMessage.contains("Failed to write to the MP4 file trailer") || errorMessage.contains("-30014") =>
      s?.p2p_err_mp4_trailer_failed,
    _ when errorMessage.contains("Failed to start video talk") || errorMessage.contains("-30050") =>
      s?.p2p_err_video_talk_failed,
    _
        when errorMessage.contains("An error has occurred while processing the response from the device") ||
            errorMessage.contains("-30060") =>
      s?.p2p_err_device_response_error,
    _ when errorMessage.contains("An error has occurred while transferring data") || errorMessage.contains("-30061") =>
      s?.p2p_err_transfer_error,
    _ when errorMessage.contains("The file does not exist") || errorMessage.contains("-30062") =>
      s?.p2p_err_file_not_exist,
    _ when errorMessage.contains("Failed to create a local file") || errorMessage.contains("-30063") =>
      s?.p2p_err_create_local_file_failed,
    _
        when errorMessage.contains("The number of downloaded files exceeds the upper limit or is 0") ||
            errorMessage.contains("-30064") =>
      s?.p2p_err_download_limit,
    _ when errorMessage.contains("Failed to delete the file") || errorMessage.contains("-30065") =>
      s?.p2p_err_file_delete_failed,
    _
        when errorMessage.contains("The name of the uploaded file exceeds the length limit") ||
            errorMessage.contains("-30100") =>
      s?.p2p_err_filename_too_long,
    _ when errorMessage.contains("mjpeg2jpeg is not supported") || errorMessage.contains("-30080") =>
      s?.p2p_err_mjpeg2jpeg_not_supported,
    _ when errorMessage.contains("The MJPEG format is not supported") || errorMessage.contains("-30081") =>
      s?.p2p_err_mjpeg_not_supported,
    _ when errorMessage.contains("The first I-frame is not received") || errorMessage.contains("-30082") =>
      s?.p2p_err_no_iframe,
    _ when errorMessage.contains("Only MJPEG streams are supported") || errorMessage.contains("-30083") =>
      s?.p2p_err_mjpeg_only,
    _
        when errorMessage.contains(
              "The cloud-stored video clips have changes in audio and video parameters and cannot be downloaded",
            ) ||
            errorMessage.contains("-30090") =>
      s?.p2p_err_cloud_av_mismatch,
    _ when errorMessage.contains("A common CameraSDK error has occurred") || errorMessage.contains("-40000") =>
      s?.p2p_err_common_sdk,
    _ when errorMessage.contains("The request parameter is empty") || errorMessage.contains("-40001") =>
      s?.p2p_err_request_param_empty,
    _ when errorMessage.contains("Failed to parse JSON") || errorMessage.contains("-40002") =>
      s?.p2p_err_json_parse_failed,
    _
        when errorMessage.contains("A common error has occurred while processing media streams") ||
            errorMessage.contains("-402000") =>
      s?.p2p_err_media_process,
    _ when errorMessage.contains("The network timed out") || errorMessage.contains("-40201") =>
      s?.p2p_err_network_timeout,
    _ when errorMessage.contains("Decoding timed out") || errorMessage.contains("-40203") => s?.p2p_err_decode_timeout,
    _ when errorMessage.contains("The user canceled media streaming") || errorMessage.contains("-40205") =>
      s?.p2p_err_user_cancel_media,
    _
        when errorMessage.contains("A common error has occurred while decoding the data") ||
            errorMessage.contains("-40300") =>
      s?.p2p_err_decode,
    _
        when errorMessage.contains("The request parameters for decoding are incorrect") ||
            errorMessage.contains("-40301") =>
      s?.p2p_err_invalid_decode_param,
    _
        when errorMessage.contains("The response parameters for decoding are incorrect") ||
            errorMessage.contains("-40302") =>
      s?.p2p_err_invalid_decode_response,
    _ when errorMessage.contains("The pixel format is not supported") || errorMessage.contains("-40303") =>
      s?.p2p_err_pixel_not_supported,
    _ when errorMessage.contains("A common error in cloud storage has occurred") || errorMessage.contains("-40400") =>
      s?.cloud_err_common,
    _
        when errorMessage.contains("The URL of the cloud-stored resource is inaccessible") ||
            errorMessage.contains("-40301") =>
      s?.cloud_err_url_inaccessible,
    _
        when errorMessage.contains("The metadata for the cloud-stored media does not exist") ||
            errorMessage.contains("-40302") =>
      s?.cloud_err_metadata_not_exist,
    _ when errorMessage.contains("A common error in recording has occurred") || errorMessage.contains("-40600") =>
      s?.record_err_common,
    _
        when errorMessage.contains("A common error in uploading and downloading has occurred") ||
            errorMessage.contains("-40800") =>
      s?.upload_download_err_common,
    _ when errorMessage.contains("No response from the device") || errorMessage.contains("-41001") =>
      s?.p2p_err_no_response,
    _
        when errorMessage.contains(
          "Failed to initialize communication over Interactive Connectivity Establishment (ICE)",
        ) =>
      s?.p2p_err_ice_failed,
    _
        when errorMessage.contains("The Datagram Transport Layer Security (DTLS) handshake failed") ||
            errorMessage.contains("2") =>
      s?.p2p_err_dtls_failed,
    _
        when errorMessage.contains(
              "A device exception has occurred while processing media streams. The P2P was disconnected while streaming",
            ) ||
            errorMessage.contains("-40206") =>
      s?.p2p_err_media_exception,
    _ when errorMessage.contains("The connection is manually canceled with break()") || errorMessage.contains("3") =>
      s?.p2p_err_break_called,
    _ when errorMessage.contains("The connection is locally closed with disconnect()") || errorMessage.contains("4") =>
      s?.p2p_err_local_disconnect,
    _
        when errorMessage.contains(
              "The connection is closed by the peer end and the disconnect() signal is received",
            ) ||
            errorMessage.contains("5") =>
      s?.p2p_err_peer_disconnect,
    _ when errorMessage.contains("DTLS authentication failed") || errorMessage.contains("9") =>
      s?.p2p_err_dtls_auth_failed,
    _ when errorMessage.contains("Failed to create an ICE, UPD, or TCP connection") || errorMessage.contains("10") =>
      s?.p2p_err_transport_failed,
    _ when errorMessage.contains("The P2P library is reset") || errorMessage.contains("11") => s?.p2p_err_library_reset,
    _
        when errorMessage.contains("The response to activation or hangup of the preconnection session timed out") ||
            errorMessage.contains("13") =>
      s?.p2p_err_preactivate_timeout,
    _ when errorMessage.contains("The preconnection session was closed") || errorMessage.contains("15") =>
      s?.p2p_err_preconn_closed,
    _ when errorMessage.contains("The preconnection is not supported by the peer end") || errorMessage.contains("16") =>
      s?.p2p_err_preconn_not_supported,
    _ when errorMessage.contains("The session was closed as expected") || errorMessage.contains("6") =>
      s?.p2p_err_session_closed_expected,
    _
        when errorMessage.contains("The device is processing a call") ||
            errorMessage.contains("13") ||
            errorMessage.contains("-113") =>
      s?.p2p_err_in_call,

    _ when errorMessage.contains("The preconnection is not supported") || errorMessage.contains("-31") =>
      s?.p2p_err_preconn_not_supported,
    _ when errorMessage.contains("The device has no available mobile data") || errorMessage.contains("-60000") =>
      s?.p2p_err_no_mobile_data,
    _
        when errorMessage.contains(
              "The current SDK version does not support the corresponding function of this device",
            ) ||
            errorMessage.contains("-60001") =>
      s?.p2p_err_sdk_version_not_supported,
    _
        when errorMessage.contains("Failed to request application resources") ||
            errorMessage.contains("14") ||
            errorMessage.contains("-114") =>
      s?.p2p_err_request_resource_failed,
    _
        when errorMessage.contains("You have called the open API to make the device run in privacy mode") ||
            errorMessage.contains("11") ||
            errorMessage.contains("-111") =>
      s?.p2p_err_privacy_mode_api,
    _
        when errorMessage.contains(
              "No data communication occurs for more than 20 minutes. The session is closed forcibly",
            ) ||
            errorMessage.contains("8") =>
      s?.p2p_err_no_data_forced_close,
    _
        when errorMessage.contains(
              "You have called the open API to manually close a session, for example, during a firmware over-the-air (OTA) update",
            ) ||
            errorMessage.contains("9") =>
      s?.p2p_err_ota_close,
    _ when errorMessage.contains("The preconnection signal is lost") || errorMessage.contains("18") =>
      s?.p2p_err_signal_lost,
    _
        when errorMessage.contains(
          "The listener for sessions is triggered. The device runs in privacy mode, so the requested session is closedThe listener for sessions is triggered. The device runs in privacy mode, so the requested session is closed",
        ) =>
      s?.p2p_err_listener_privacy_closed,
    _ when errorMessage.contains("The operation failed") || errorMessage.contains("-1030") =>
      s?.p2p_err_operation_failed,
    _
        when errorMessage.contains("The operation failed (such as sending commands, subscribing, unsubscribing).") ||
            errorMessage.contains("-60") =>
      s?.p2p_err_operation_failed_2,
    _ when errorMessage.contains("The peer has terminated the P2P communication") || errorMessage.contains("-100") =>
      s?.p2p_err_peer_terminated,
    _
        when errorMessage.contains("You have called the open API to exit the P2P module") ||
            errorMessage.contains("-110") ||
            errorMessage.contains("10") =>
      s?.p2p_err_exit_module,
    _
        when errorMessage.contains("The SDK is uninitialized") ||
            errorMessage.contains("-1150") ||
            errorMessage.contains("-1") =>
      s?.p2p_err_uninitialized,
    // ===== IPC SDK ERROR DESCRIPTIONS =====
    _ when errorMessage.contains("The request parameter is invalid") || errorMessage.contains("-1000") =>
      s?.ipc_err_invalid_param,
    _ when errorMessage.contains("The API request failed") || errorMessage.contains("-1001") => s?.ipc_err_api_failed,
    _ when errorMessage.contains("Invalid data was returned in the response") || errorMessage.contains("-1002") =>
      s?.ipc_err_invalid_data,
    _ when errorMessage.contains("Required parameters are missing") || errorMessage.contains("-1303") =>
      s?.ipc_err_missing_params,
    _
        when errorMessage.contains("Required parameters are missing in the IPC SDK API response") ||
            errorMessage.contains("-1310") =>
      s?.ipc_err_missing_params_response,
    _ when errorMessage.contains("The service API is not implemented") || errorMessage.contains("-1320") =>
      s?.ipc_err_api_not_implemented,
    _ when errorMessage.contains("The API call is blocked") || errorMessage.contains("-1321") => s?.ipc_err_api_blocked,
    _ when errorMessage.contains("Failed to create the file") || errorMessage.contains("-1330") =>
      s?.ipc_err_create_file_failed,
    _ when errorMessage.contains("Failed to write the file to a local directory") || errorMessage.contains("-1331") =>
      s?.ipc_err_write_file_failed,
    _ when errorMessage.contains("Failed to compress the image") || errorMessage.contains("-1332") =>
      s?.ipc_err_compress_image_failed,
    _ when errorMessage.contains("Failed to save data to the system album") || errorMessage.contains("-1340") =>
      s?.ipc_err_save_to_album_failed,
    _ when errorMessage.contains("The Camera object is uninitialized or destroyed") || errorMessage.contains("-1360") =>
      s?.ipc_err_camera_uninitialized_or_destroyed,
    _ when errorMessage.contains("Failed to create the Camera object") => s?.ipc_err_camera_create_failed,
    _
        when errorMessage.contains("The Camera connection has an exception or is not created") ||
            errorMessage.contains("-1362") =>
      s?.ipc_err_camera_connection_exception,
    _
        when errorMessage.contains("The video talk parameters are not set for the Camera object") ||
            errorMessage.contains("-1363") =>
      s?.ipc_err_video_talk_not_set,
    _
        when errorMessage.contains(
              "Failed to bind Camera with the view object. Check the API method for implementing the view object",
            ) ||
            errorMessage.contains("-1364") =>
      s?.ipc_err_camera_bind_view_failed,
    _
        when errorMessage.contains("Failed to create the Network Video Recorder (NVR) object") ||
            errorMessage.contains("-1370") =>
      s?.ipc_err_nvr_create_failed,
    _ when errorMessage.contains("The connection to the NVR is not supported") || errorMessage.contains("-1371") =>
      s?.ipc_err_nvr_connection_not_supported,
    _
        when errorMessage.contains("The NVR does not support the one-channel connection.") ||
            errorMessage.contains("-1372") =>
      s?.ipc_err_nvr_single_channel_not_supported,
    _
        when errorMessage.contains("The parentId of the sub-device does not match the devId of the main device NVR.") ||
            errorMessage.contains("-1373") =>
      s?.ipc_err_nvr_parent_id_mismatch,
    _ when errorMessage.contains("The nodeId of the sub-device is empty") || errorMessage.contains("-1000") =>
      s?.ipc_err_nvr_node_empty,
    _
        when errorMessage.contains("The sub-device channel is not associated with the IPC SDK.") ||
            errorMessage.contains("-1374") =>
      s?.ipc_err_nvr_channel_not_associated,
    _
        when errorMessage.contains(
              "The main device NVR has been connected. When the sub-device called disconnect(), an error message has been returned.",
            ) ||
            errorMessage.contains("-1376") =>
      s?.ipc_err_nvr_already_connected,
    _
        when errorMessage.contains("The capability of the main device NVR has not been reported.") ||
            errorMessage.contains("-1377") =>
      s?.ipc_err_nvr_capability_not_reported,
    _
        when errorMessage.contains(
              "An error has occurred while processing constructor parameters for a direct connection between the app and the device",
            ) ||
            errorMessage.contains("-1391") =>
      s?.ipc_err_direct_conn_param_error,
    _
        when errorMessage.contains("Failed to directly connect to the device over a local area network (LAN)") ||
            errorMessage.contains("-1392") =>
      s?.ipc_err_direct_conn_failed,
    _ when errorMessage.contains("The data point (DP) is not supported") || errorMessage.contains("-1400") =>
      s?.ipc_err_dp_not_supported,
    _ when errorMessage.contains("The format of the DP sent is invalid") || errorMessage.contains("-1401") =>
      s?.ipc_err_dp_invalid_format,
    _
        when errorMessage.contains(
              "Site favorites cannot be added during panoramic auto-patrol and site favorite auto-patrol",
            ) ||
            errorMessage.contains('-1431') =>
      s?.ipc_err_site_favorite_forbidden,
    _
        when errorMessage.contains(
              "The number of site favorites is less than 2, so site favorite auto-patrol cannot be enabled",
            ) ||
            errorMessage.contains('-1432') =>
      s?.ipc_err_site_favorite_less_than_two,
    _
        when errorMessage.contains("Failed to stop previewing. The device is running in the non-previewing state") ||
            errorMessage.contains('-1440') =>
      s?.ipc_err_preview_stop_failed,
    _ when errorMessage.contains("The message attachment type is not supported") || errorMessage.contains('-1500') =>
      s?.ipc_err_msg_attach_not_supported,
    _
        when errorMessage.contains("The cloud storage configuration configDataTag is empty in the response.") ||
            errorMessage.contains('-2000') =>
      s?.ipc_err_cloud_config_empty,
    _
        when errorMessage.contains("The authentication information for cloud storage is empty") ||
            errorMessage.contains('-2001') =>
      s?.ipc_err_cloud_auth_empty,
    _
        when errorMessage.contains("Failed to parse the URL for playing cloud-stored resources") ||
            errorMessage.contains('-2002') =>
      s?.ipc_err_cloud_url_parse_failed,
    _
        when errorMessage.contains("Cloud storage does not include any information about extracted frames") ||
            errorMessage.contains('-2003') =>
      s?.ipc_err_cloud_no_frames,
    _ when errorMessage.contains("Failed to process doorbell calls.") || errorMessage.contains('-1431') =>
      s?.ipc_err_doorbell_process_failed,
    _
        when errorMessage.contains(
              "The doorbell call was answered by another member when an API request was made to answer it.",
            ) ||
            errorMessage.contains('-2300') =>
      s?.ipc_err_doorbell_answered_elsewhere,
    _
        when errorMessage.contains("The doorbell call timed out when an API request was made to answer it") ||
            errorMessage.contains('-2301') =>
      s?.ipc_err_doorbell_timeout,
    _
        when errorMessage.contains(
              "The doorbell call had been answered when an API request was made to answer it again",
            ) ||
            errorMessage.contains("-2304") =>
      s?.ipc_err_doorbell_already_answered,
    _
        when errorMessage.contains("An API request was made to hang up a doorbell call after it was not answered") ||
            errorMessage.contains("-2305") =>
      s?.ipc_err_doorbell_hangup_after_no_answer,
    _ when errorMessage.contains("The device type is not supported") || errorMessage.contains("-2306") =>
      s?.ipc_err_device_type_not_supported,
    _ when errorMessage.contains("The call data is invalid") || errorMessage.contains("-2503") =>
      s?.ipc_err_call_data_invalid,
    _ when errorMessage.contains("ICallInterfaceProvider is not registered") || errorMessage.contains("-2504") =>
      s?.ipc_err_call_provider_not_registered,
    _ when errorMessage.contains("The sessionId is invalid") || errorMessage.contains("-2508") =>
      s?.ipc_err_invalid_session_id,
    _ when errorMessage.contains("The call was declined") || errorMessage.contains("-2510") => s?.call_err_declined,
    _ when errorMessage.contains("The line was busy") || errorMessage.contains("-2511") => s?.call_err_busy,
    _ when errorMessage.contains("The call was not answered") || errorMessage.contains("-2512") =>
      s?.call_err_not_answered,
    _ when errorMessage.contains("The call was hung up") || errorMessage.contains("-2513") => s?.call_err_hung_up,
    _ when errorMessage.contains("On a call") || errorMessage.contains("-2520") => s?.call_err_on_call,
    _ when errorMessage.contains("The call was declined on another device") || errorMessage.contains("-2521") =>
      s?.call_err_declined_other_device,
    _ when errorMessage.contains("The call was answered on another device") || errorMessage.contains("-2522") =>
      s?.call_err_answered_other_device,
    _ when errorMessage.contains("The call was canceled.") || errorMessage.contains("-2523") => s?.call_err_canceled,
    _ when errorMessage.contains("The call timed out") || errorMessage.contains("-2530") => s?.call_err_timeout,
    _ when errorMessage.contains("Failed to create a P2P connection") || errorMessage.contains("-2531") =>
      s?.p2p_err_connection_failed,
    _ when errorMessage.contains("The P2P connection was disconnected") || errorMessage.contains("-2532") =>
      s?.p2p_err_disconnected,
    _ when errorMessage.contains("The call was ended through the cloud") || errorMessage.contains("-2533") =>
      s?.call_err_ended_by_cloud,
    _ when errorMessage.contains("The device does not support continuous playback") || errorMessage.contains("-2600") =>
      s?.ipc_err_no_continuous_playback,
    _ when errorMessage.contains("The Camera object is not created") || errorMessage.contains("-10000") =>
      s?.ipc_err_camera_not_created,
    _ when errorMessage.contains("The device is not connected") || errorMessage.contains("-10001") =>
      s?.ipc_err_device_not_connected,
    _ when errorMessage.contains("The Camera object is uninitialized") || errorMessage.contains("-1360") =>
      s?.ipc_err_camera_uninitialized,
    _ when errorMessage.contains("The Camera connection has an exception") || errorMessage.contains("-1362") =>
      s?.ipc_err_camera_not_connected,
    _ when errorMessage.contains("Failed to bind Camera") || errorMessage.contains("-1364") =>
      s?.ipc_err_view_bind_failed,
    _ when errorMessage.contains("The locally connected device is offline") || errorMessage.contains("-1390") =>
      s?.ipc_err_local_device_offline,
    _ when errorMessage.contains("The data point (DP) is not supported") || errorMessage.contains("-1400") =>
      s?.ipc_err_dp_not_supported,
    _ when errorMessage.contains("The DP query timed out") || errorMessage.contains("-1402") => s?.ipc_err_dp_timeout,
    _ when errorMessage.contains("PTZ control is not supported") || errorMessage.contains("-1430") =>
      s?.ipc_err_ptz_not_supported,
    _ when errorMessage.contains("Failed to stop previewing") || errorMessage.contains("-1440") =>
      s?.ipc_err_stop_preview_failed,
    _ when errorMessage.contains("Failed to download the encrypted image") || errorMessage.contains("-1530") =>
      s?.ipc_err_encrypted_image_download_failed,
    _ when errorMessage.contains("Failed to get the user information") || errorMessage.contains("-1600") =>
      s?.ipc_err_user_info_failed,
    _ when errorMessage.contains("Incorrect email verification code") => s?.invalid_email_verification_code,
    _
        when errorMessage.contains("You have entered too many wrong passwords. Please try again 5 minutes later") ||
            errorMessage.contains("Nhập sai mật khẩu quá nhiều lần. Vui lòng thử lại sau 5 phút") ||
            errorMessage.contains("USER_PASSWD_ERROR_TIMES_TOO_MANY_1") =>
      s?.too_many_wrong_passwords,
    _ when errorMessage.contains("Session is not exist and need login again") => s?.seassion_failed,
    _ when errorMessage.contains("Requests are too frequent. Please try again later") => s?.required_frequent,
    _ when errorMessage.contains("The password is too simple") => s?.password_too_simple,
    _ when errorMessage.contains("format_password") => s?.format_password,
    _ when errorMessage.contains("invalid_format") => s?.invalid_format,
    _ when errorMessage.contains("New password must be different from old password") => s?.different_password,
    _ when errorMessage.contains("Network error") => s?.network_error,
    _ when errorMessage.contains("SCAN_DEVICE_ACTIVE_REPEAT") => s?.scan_device_active_repeat,

    _ => errorMessage,
  };
}
