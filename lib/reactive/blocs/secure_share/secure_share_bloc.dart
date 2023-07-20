import 'dart:async';

import 'package:bloc/bloc.dart';

part 'secure_share_event.dart';
part 'secure_share_state.dart';

class SecureShareBloc extends Bloc<SecureShareEvent, SecureShareState> {
  SecureShareBloc() : super(UninitializedState()) {
    on<GetSecureSharesEvent>(_onGetSecureSharesEvent);
    on<CreateSecureShareEvent>(_onCreateSecureShareEvent);
    on<DeleteSecureShareEvent>(_onDeleteSecureShareEvent);
    on<UpdateSecureShareEvent>(_onUpdateSecureShareEvent);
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

  Future<void> _onUpdateAppDeviceEvent(UpdateAppDeviceEvent event, Emitter<AppDeviceState> emit) async {
    emit(UpdatingAppDeviceState());
    try {
      final appDevice = await _appDeviceService.update(data: event.data);
      emit(AppDeviceUpdatedState(appDevice: appDevice));
    } on Exception catch (e) {
      emit(UpdatingAppDeviceErrorState(message: e.toString()));
    }
  }
}
