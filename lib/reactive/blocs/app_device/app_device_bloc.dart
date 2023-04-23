import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../models/app_device.dart';
import '../../../services/app_device_service.dart';

part 'app_device_event.dart';
part 'app_device_state.dart';

class AppDeviceBloc extends Bloc<AppDeviceEvent, AppDeviceState> {
  AppDeviceBloc() : super(UninitializedState()) {
    on<GetAppDevicesEvent>(_onGetAppDevicesEvent);
  }

  final _appDeviceService = AppDeviceService();

  AppDeviceState get initialState => UninitializedState();

  Future<void> _onGetAppDevicesEvent(GetAppDevicesEvent event, Emitter<AppDeviceState> emit) async {
    emit(RetrievingAppDevicesState());
    try {
      final appDevices = await _appDeviceService.get();
      emit(AppDevicesRetrievedState(appDevices: appDevices));
    } on Exception catch (e) {
      emit(RetrievingAppDevicesErrorState(message: e.toString()));
    }
  }
}
