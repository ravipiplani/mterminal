// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Invoice _$InvoiceFromJson(Map<String, dynamic> json) => Invoice(
      dueOn: DateTime.parse(json['due_on'] as String),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isAttempted: json['is_attempted'] as bool,
      isPaid: json['is_paid'] as bool,
      paidAt: DateTime.parse(json['paid_at'] as String),
      pdf: json['pdf'] as String?,
      id: json['id'] as int,
    );

Map<String, dynamic> _$InvoiceToJson(Invoice instance) => <String, dynamic>{
      'id': instance.id,
      'due_on': instance.dueOn.toIso8601String(),
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate.toIso8601String(),
      'is_attempted': instance.isAttempted,
      'is_paid': instance.isPaid,
      'paid_at': instance.paidAt.toIso8601String(),
      'pdf': instance.pdf,
    };
