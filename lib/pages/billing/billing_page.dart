import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/invoice.dart';
import '../../reactive/blocs/billing/billing_bloc.dart';
import '../../utilities/helper.dart';
import '../../widgets/title_card.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  @override
  void initState() {
    BlocProvider.of<BillingBloc>(context).add(GetInvoicesEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        children: [
          TitleCard(
              title: 'Invoices',
              child: BlocBuilder<BillingBloc, BillingState>(builder: (context, state) {
                final invoices = <Invoice>[];
                if (state is InvoicesRetrievedState) {
                  invoices.addAll(state.invoices);
                }
                return ListView(
                    shrinkWrap: true,
                    children: invoices
                        .map((invoice) => Card(
                              child: ListTile(
                                title: Text('Invoice #${invoice.id}'),
                                subtitle: invoice.isPaid
                                    ? Text('Paid on ${DateFormat(Keys.ddMMMMyHma).format(invoice.paidAt!.toLocal())}')
                                    : Text('Due on ${DateFormat(Keys.ddMMMMyHma).format(invoice.dueOn.toLocal())}'),
                                trailing: invoice.isPaid
                                    ? TextButton(onPressed: () {}, child: const Text('View Invoice'))
                                    : TextButton(
                                        onPressed: () {
                                          if (kIsWeb) {
                                            Get.toNamed(AppRouter.paymentInitiatePageRoute, parameters: {
                                              Keys.subscriptionPlanId: invoice.subscriptionPlanId.toString(),
                                              Keys.invoiceId: invoice.id.toString()
                                            });
                                          } else {
                                            Helper.openUrl(url: 'https://google.com');
                                            // Helper.openUrl(url: '${Endpoint.app}/${AppRouter.paymentInitiatePageRoute}');
                                          }
                                        },
                                        child: const Text('Pay Now')),
                              ),
                            ))
                        .toList());
              })),
        ],
      ),
    );
  }
}
