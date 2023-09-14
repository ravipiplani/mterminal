import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:provider/provider.dart';

import '../../app_router.dart';
import '../../config/endpoint.dart';
import '../../config/images.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/host.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/host_service.dart';
import '../../utilities/analytics.dart';
import '../../utilities/helper.dart';
import '../../utilities/preferences.dart';
import '../../widgets/action_tile.dart';
import 'add_host.dart';

class HostPage extends StatefulWidget {
  const HostPage({super.key});

  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  late AppProvider _readAppProvider;
  late Future<List<Host>> _futureHosts;

  @override
  void initState() {
    _futureHosts = _getHosts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _readAppProvider = context.read<AppProvider>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Host>>(
          future: _futureHosts,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.connectionState == ConnectionState.done && (!snapshot.hasData || snapshot.data!.isEmpty)) {
              return Center(
                  child: Image(
                image: const AssetImage(Images.addTask),
                width: Device.grid(context) * (Device.isDesktop(context) ? 2 : 4),
              ));
            }
            final groupedHosts = snapshot.data!.groupBy((p0) => p0.tag?.name);
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: groupedHosts.keys.map((tagName) {
                    final hosts = groupedHosts[tagName];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              tagName != null ? '#$tagName' : 'Uncategorized',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (tagName != null)
                              Text(
                                ' (Tag)',
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Colors.grey[500]),
                              ),
                          ],
                        ),
                        Wrap(
                          children: hosts!
                              .map((host) => Container(
                                    width: 360,
                                    margin: EdgeInsets.only(right: Device.margin(context), bottom: Device.margin(context)),
                                    child: ActionTile(
                                        title: host.name,
                                        subTitle: host.tag != null ? '#${host.tag!.name}' : '',
                                        leading: CircleAvatar(child: Text(host.name[0].toUpperCase())),
                                        actions: [
                                          IconButton(
                                              onPressed: () {
                                                showModalSideSheet(
                                                    context: context,
                                                    width: Device.isMobile(context) ? Device.width(context) : null,
                                                    barrierDismissible: true,
                                                    withCloseControll: false,
                                                    body: AddHost(host: host, callback: _refresh));
                                              },
                                              icon: Icon(
                                                Icons.edit,
                                                color: Theme.of(context).disabledColor,
                                              ))
                                        ],
                                        trailingIcon: Icons.arrow_forward,
                                        onIconPressed: () {
                                          final hostConnected = Helper.activateTerminal(appProvider: _readAppProvider, host: host);
                                          if (!hostConnected) {
                                            _showConnectionLimitError;
                                          }
                                        }),
                                  ))
                              .toList(),
                        )
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          showModalSideSheet(
              context: context,
              width: Device.isMobile(context) ? Device.width(context) : null,
              barrierDismissible: true,
              withCloseControll: false,
              body: AddHost(callback: _refresh));
        },
        label: const Text('Add Host'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Future<List<Host>> _getHosts() async {
    final hostService = HostService();
    final hosts = await hostService.get();
    return hosts;
  }

  void _refresh(Host host) {
    setState(() {
      _futureHosts = _getHosts();
    });
  }

  void get _showConnectionLimitError => showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(Icons.error, color: Theme.of(context).colorScheme.error),
          title: Text('Connection Limit'.toUpperCase()),
          content: const Text('On free plan, you can only connect to 2 remote servers at a time.'),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
                onPressed: () {
                  Analytics.logButton(name: 'Upgrade');
                  if (kIsWeb) {
                    Get.toNamed(AppRouter.pricingPageRoute);
                  } else {
                    final uri = Uri.http(Endpoint.app, AppRouter.authAutoLoginPageRoute,
                        {Keys.refresh: Preferences.getString(Keys.refreshToken), Keys.redirectTo: AppRouter.pricingPageRoute});
                    Helper.openUrl(url: uri.toString());
                  }
                },
                child: const Text('UPGRADE'))
          ],
        );
      });
}
