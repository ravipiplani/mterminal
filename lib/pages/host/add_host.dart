import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:sqflite/sqflite.dart';
import 'package:connect/layout/device.dart';
import 'package:connect/models/tag.dart';
import 'package:connect/pages/credential/add_credential.dart';
import 'package:connect/services/host_service.dart';
import 'package:connect/services/tag_service.dart';

import '../../config/keys.dart';
import '../../models/credential.dart';
import '../../models/host.dart';
import '../../services/credential_service.dart';

class AddHost extends StatefulWidget {
  const AddHost({super.key, this.host, this.callback});

  final Host? host;
  final VoidCallback? callback;

  @override
  State<AddHost> createState() => _AddHostState();
}

class _AddHostState extends State<AddHost> {
  final _addHostForm = GlobalKey<FormBuilderState>();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _hostService = HostService();

  late Future<List<Credential>> _futureCredentials;
  late Future<List<Tag>> _futureTags;
  late Map<String, dynamic> _initialValue;

  @override
  void initState() {
    _futureCredentials = _getCredentials();
    _futureTags = _getTags();
    _initialValue = widget.host != null ? widget.host!.toJson() : {};
    if (widget.host != null) {
      _initialValue.addAll({
        Keys.credentialId: widget.host!.credential.id,
        Keys.tagId: widget.host!.tag.id,
      });
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Host'),
        centerTitle: false,
        actions: [const Icon(Icons.computer), SizedBox(width: Device.margin(context))],
      ),
      body: _body,
      persistentFooterButtons: [
        if (widget.host != null)
          TextButton(
              onPressed: () {
                _deleteHost();
              },
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).disabledColor),
              child: const Text('Delete Host')),
        ElevatedButton(
            onPressed: () async {
              if (_addHostForm.currentState!.saveAndValidate()) {
                final data = <String, dynamic>{};
                data.addAll(_addHostForm.currentState!.value);
                try {
                  if (widget.host != null) {
                    await _hostService.update(id: widget.host!.id, details: data);
                  } else {
                    await _hostService.insert(details: data);
                  }
                  _goBack();
                  Get.snackbar('Host ${widget.host != null ? 'updated' : 'added'} successfully.', data[Keys.name], snackPosition: SnackPosition.BOTTOM);
                } on DatabaseException catch (e) {
                  if (e.getResultCode() == 2067) {
                    _scaffoldMessengerKey.currentState!.showSnackBar(SnackBar(
                      content: const Text('Failed. The key with the given name already exists'),
                      backgroundColor: Theme.of(context).errorColor,
                    ));
                  }
                }
              }
            },
            child: Text(widget.host != null ? 'Update' : 'Add'))
      ],
    );
  }

  Widget get _body => FormBuilder(
        key: _addHostForm,
        initialValue: _initialValue,
        child: Container(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormBuilderTextField(
                name: Keys.name,
                decoration: const InputDecoration(label: Text('Name')),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
              ),
              SizedBox(height: Device.margin(context)),
              FormBuilderTextField(
                name: Keys.address,
                decoration: const InputDecoration(label: Text('Address')),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
              ),
              SizedBox(height: Device.margin(context)),
              FormBuilderTextField(
                name: Keys.port,
                initialValue: '22',
                decoration: const InputDecoration(label: Text('Port')),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
              ),
              SizedBox(height: Device.margin(context)),
              FormBuilderTextField(
                name: Keys.username,
                decoration: const InputDecoration(label: Text('Username')),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
              ),
              SizedBox(height: Device.margin(context)),
              FutureBuilder<List<Credential>>(
                  future: _futureCredentials,
                  builder: (context, snapshot) {
                    return FormBuilderDropdown<int>(
                        name: Keys.credentialId,
                        enabled: snapshot.connectionState == ConnectionState.done,
                        decoration: const InputDecoration(label: Text('Credential')),
                        items: snapshot.connectionState == ConnectionState.done && snapshot.hasData
                            ? snapshot.data!.map((credential) => DropdownMenuItem<int>(value: credential.id, child: Text(credential.name))).toList()
                            : []);
                  }),
              TextButton(
                  onPressed: () {
                    showModalSideSheet(context: context, withCloseControll: false, body: AddCredential(callback: _refresh));
                  },
                  child: const Text('Add Credential')),
              SizedBox(height: Device.margin(context)),
              FutureBuilder<List<Tag>>(
                  future: _futureTags,
                  builder: (context, snapshot) {
                    return FormBuilderDropdown<int>(
                        name: Keys.tagId,
                        enabled: snapshot.connectionState == ConnectionState.done,
                        decoration: const InputDecoration(label: Text('Tag')),
                        items: snapshot.connectionState == ConnectionState.done && snapshot.hasData
                            ? snapshot.data!.map((tag) => DropdownMenuItem<int>(value: tag.id, child: Text(tag.name))).toList()
                            : []);
                  }),
              TextButton(
                  onPressed: () {
                    showModalSideSheet(context: context, withCloseControll: false, body: const AddCredential());
                  },
                  child: const Text('Add Tag')),
            ],
          ),
        ),
      );

  void _goBack() {
    Get.back();
    if (widget.callback != null) {
      widget.callback!();
    }
  }

  Future<List<Credential>> _getCredentials() async {
    final credentialService = CredentialService();
    final credentials = await credentialService.get();
    return credentials;
  }

  Future<List<Tag>> _getTags() async {
    final tagService = TagService();
    final tags = await tagService.get();
    return tags;
  }

  void _deleteHost() async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            icon: const Icon(Icons.delete),
            title: Text(widget.host!.name),
            content: const Text('Are you sure you want to delete the host?'),
            actions: [
              TextButton(onPressed: () {
                Get.back();
              }, style: TextButton.styleFrom(foregroundColor: Theme.of(context).disabledColor), child: const Text('Cancel')),
              ElevatedButton(onPressed: () async {
                await _hostService.delete(id: widget.host!.id);
                Get.back();
                _goBack();
                Get.snackbar('Host deleted successfully.', widget.host!.name, snackPosition: SnackPosition.BOTTOM);
              }, child: const Text('Delete'))
            ],
          );
        });
  }

  void _refresh() {
    setState(() {
      _futureCredentials = _getCredentials();
      _futureTags = _getTags();
    });
  }
}
