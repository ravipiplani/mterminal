import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/keys.dart';
import '../services/host_service.dart';
import '../services/tag_service.dart';

enum SyncStatus { notSynced, inProgress, completed, failed }

mixin MTerminalSync {
  static final _tagService = TagService();
  static final _hostService = HostService();

  static final status = ValueNotifier<SyncStatus>(SyncStatus.notSynced);

  static Future<void> get start async {
    status.value = SyncStatus.inProgress;
    try {
      await _syncTags();
      await _syncHosts();
      status.value = SyncStatus.completed;
    } on Exception {
      status.value = SyncStatus.failed;
    }
  }

  static Future<void> _syncTags() async {
    /* sync tags
    1. Get tags from remote
        for each remote tag, check if it exists on local, if not - create it on local
    2. Get tags on local:
        Create on remote where remote_id is null
        Update local or remote based on updated_on timestamp
     */
    final remoteTags = await _tagService.get(onRemote: true);
    final localTags = await _tagService.get();

    // create new local tags on remote
    final tagsMissingOnRemote = localTags.where((element) => element.remoteId == null).toList();
    for (final tag in tagsMissingOnRemote) {
      final remoteTag = await _tagService.insert(details: {Keys.name: tag.name}, onRemote: true);
      await _tagService.update(id: tag.id, details: {Keys.remoteId: remoteTag.id, Keys.remoteUpdatedOn: remoteTag.updatedAt?.toLocal().toIso8601String()});
    }

    var tagsMissingOnLocal = 0;
    var localTagUpdatedOnRemote = 0;
    var remoteTagUpdatedOnLocal = 0;
    for (final remoteTag in remoteTags) {
      final localTag = localTags.firstWhereOrNull((element) => element.remoteId == remoteTag.id);
      if (localTag == null) {
        // create local tag
        tagsMissingOnLocal++;
        await _tagService
            .insert(details: {Keys.name: remoteTag.name, Keys.remoteId: remoteTag.id, Keys.remoteUpdatedOn: remoteTag.updatedAt?.toLocal().toIso8601String()});
      } else if (localTag.localUpdatedOn != null) {
        if (localTag.localUpdatedOn!.isBefore(remoteTag.updatedAt!)) {
          // update local
          remoteTagUpdatedOnLocal++;
          await _tagService.update(
              id: localTag.id,
              details: {Keys.name: remoteTag.name, Keys.localUpdatedOn: null, Keys.remoteUpdatedOn: remoteTag.updatedAt?.toLocal().toIso8601String()});
        } else {
          // update remote
          localTagUpdatedOnRemote++;
          final updatedRemoteTag = await _tagService.update(id: remoteTag.id, details: {Keys.name: localTag.name}, onRemote: true);
          await _tagService
              .update(id: localTag.id, details: {Keys.localUpdatedOn: null, Keys.remoteUpdatedOn: updatedRemoteTag.updatedAt?.toLocal().toIso8601String()});
        }
      } else if (localTag.remoteUpdatedOn != null && (localTag.remoteUpdatedOn?.isBefore(remoteTag.updatedAt!) ?? false)) {
        remoteTagUpdatedOnLocal++;
        await _tagService.update(
            id: localTag.id,
            details: {Keys.name: remoteTag.name, Keys.localUpdatedOn: null, Keys.remoteUpdatedOn: remoteTag.updatedAt?.toLocal().toIso8601String()});
      }
    }

    print('New tags created on remote: ${tagsMissingOnRemote.length}');
    print('New tags created on local: $tagsMissingOnLocal');
    print('Local tags updated on remote: $localTagUpdatedOnRemote');
    print('Remote tags updated on local: $remoteTagUpdatedOnLocal');
  }

  static Future<void> _syncHosts() async {
    /* sync hosts
    1. Get hosts from remote
        for each remote host, check if it exists on local, if not - create it on local
    2. Get hosts on local:
        Create on remote where remote_id is null
        Update local or remote based on updated_on timestamp
     */
    final remoteHosts = await _hostService.get(onRemote: true);
    final localHosts = await _hostService.get();

    // create new local hosts on remote
    final hostsMissingOnRemote = localHosts.where((element) => element.remoteId == null).toList();
    for (final host in hostsMissingOnRemote) {
      final remoteHost = await _hostService.insert(
          details: {Keys.name: host.name, Keys.address: host.address, Keys.port: host.port, Keys.username: host.username, Keys.tagId: host.tag.id},
          onRemote: true);
      await _hostService.update(id: host.id, details: {Keys.remoteId: remoteHost.id, Keys.remoteUpdatedOn: remoteHost.updatedAt?.toLocal().toIso8601String()});
    }

    var hostsMissingOnLocal = 0;
    var localHostUpdatedOnRemote = 0;
    var remoteHostUpdatedOnLocal = 0;
    for (final remoteHost in remoteHosts) {
      final localHost = localHosts.firstWhereOrNull((element) => element.remoteId == remoteHost.id);
      if (localHost == null) {
        // create local host
        hostsMissingOnLocal++;
        await _hostService.insert(details: {
          Keys.name: remoteHost.name,
          Keys.address: remoteHost.address,
          Keys.port: remoteHost.port,
          Keys.username: remoteHost.username,
          Keys.tagId: remoteHost.tag.id,
          Keys.remoteId: remoteHost.id,
          Keys.remoteUpdatedOn: remoteHost.updatedAt?.toLocal().toIso8601String()
        });
      } else if (localHost.localUpdatedOn != null) {
        if (localHost.localUpdatedOn!.isBefore(remoteHost.updatedAt!)) {
          // update local
          remoteHostUpdatedOnLocal++;
          await _hostService.update(id: localHost.id, details: {
            Keys.name: remoteHost.name,
            Keys.address: remoteHost.address,
            Keys.port: remoteHost.port,
            Keys.username: remoteHost.username,
            Keys.tagId: remoteHost.tag.id,
            Keys.localUpdatedOn: null,
            Keys.remoteUpdatedOn: remoteHost.updatedAt?.toLocal().toIso8601String()
          });
        } else {
          // update remote
          localHostUpdatedOnRemote++;
          final updatedRemoteHost = await _hostService.update(
              id: remoteHost.id,
              details: {
                Keys.name: remoteHost.name,
                Keys.address: remoteHost.address,
                Keys.port: remoteHost.port,
                Keys.username: remoteHost.username,
                Keys.tagId: remoteHost.tag.id
              },
              onRemote: true);
          await _hostService
              .update(id: localHost.id, details: {Keys.localUpdatedOn: null, Keys.remoteUpdatedOn: updatedRemoteHost.updatedAt?.toLocal().toIso8601String()});
        }
      } else if (localHost.remoteUpdatedOn != null && (localHost.remoteUpdatedOn?.isBefore(remoteHost.updatedAt!) ?? false)) {
        remoteHostUpdatedOnLocal++;
        await _hostService.update(id: localHost.id, details: {
          Keys.name: remoteHost.name,
          Keys.address: remoteHost.address,
          Keys.port: remoteHost.port,
          Keys.username: remoteHost.username,
          Keys.tagId: remoteHost.tag.id,
          Keys.localUpdatedOn: null,
          Keys.remoteUpdatedOn: remoteHost.updatedAt?.toLocal().toIso8601String()
        });
      }
    }

    print('New tags created on remote: ${hostsMissingOnRemote.length}');
    print('New tags created on local: $hostsMissingOnLocal');
    print('Local tags updated on remote: $localHostUpdatedOnRemote');
    print('Remote tags updated on local: $remoteHostUpdatedOnLocal');
  }
}
