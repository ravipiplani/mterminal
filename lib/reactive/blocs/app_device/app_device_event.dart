part of 'app_device_bloc.dart';

abstract class AppDeviceEvent {}

class UninitializedEvent extends AppDeviceEvent {}

class GetAppDevicesEvent extends AppDeviceEvent {}

class UpdateAppDeviceEvent extends AppDeviceEvent {
  UpdateAppDeviceEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}
