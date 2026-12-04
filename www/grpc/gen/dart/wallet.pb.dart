// This is a generated file - do not edit.
//
// Generated from wallet.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'transaction.pbenum.dart' as $0;
import 'wallet.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'wallet.pbenum.dart';

/// AddressInfo contains detailed information about a wallet address.
class AddressInfo extends $pb.GeneratedMessage {
  factory AddressInfo({
    $core.String? address,
    $core.String? publicKey,
    $core.String? label,
    $core.String? path,
    AddressType? addressType,
    $fixnum.Int64? balance,
    $fixnum.Int64? stake,
  }) {
    final result = AddressInfo._();
    if (address != null) result.address = address;
    if (publicKey != null) result.publicKey = publicKey;
    if (label != null) result.label = label;
    if (path != null) result.path = path;
    if (addressType != null) result.addressType = addressType;
    if (balance != null) result.balance = balance;
    if (stake != null) result.stake = stake;
    return result;
  }

  AddressInfo._();

  factory AddressInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddressInfo()..mergeFromBuffer(data, registry);
  factory AddressInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddressInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddressInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: AddressInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'address')
    ..aOS(2, _omitFieldNames ? '' : 'publicKey')
    ..aOS(3, _omitFieldNames ? '' : 'label')
    ..aOS(4, _omitFieldNames ? '' : 'path')
    ..aE<AddressType>(5, _omitFieldNames ? '' : 'addressType',
        enumValues: AddressType.values)
    ..aInt64(6, _omitFieldNames ? '' : 'balance')
    ..aInt64(7, _omitFieldNames ? '' : 'stake')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddressInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddressInfo copyWith(void Function(AddressInfo) updates) =>
      super.copyWith((message) => updates(message as AddressInfo))
          as AddressInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddressInfo() / AddressInfo.new instead')
  static AddressInfo create() => AddressInfo._();
  static $pb.GeneratedMessage $_createMessage() => AddressInfo._();
  @$core.override
  AddressInfo createEmptyInstance() => AddressInfo._();
  @$core.pragma('dart2js:noInline')
  static AddressInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddressInfo>(
          AddressInfo.$_createMessage);
  static AddressInfo? _defaultInstance;

  /// The address string.
  @$pb.TagNumber(1)
  $core.String get address => $_getSZ(0);
  @$pb.TagNumber(1)
  set address($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearAddress() => $_clearField(1);

  /// The public key associated with the address.
  @$pb.TagNumber(2)
  $core.String get publicKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set publicKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPublicKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearPublicKey() => $_clearField(2);

  /// A human-readable label associated with the address.
  @$pb.TagNumber(3)
  $core.String get label => $_getSZ(2);
  @$pb.TagNumber(3)
  set label($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLabel() => $_clearField(3);

  /// The Hierarchical Deterministic (HD) path of the address within the wallet.
  @$pb.TagNumber(4)
  $core.String get path => $_getSZ(3);
  @$pb.TagNumber(4)
  set path($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearPath() => $_clearField(4);

  /// The type of the address.
  @$pb.TagNumber(5)
  AddressType get addressType => $_getN(4);
  @$pb.TagNumber(5)
  set addressType(AddressType value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasAddressType() => $_has(4);
  @$pb.TagNumber(5)
  void clearAddressType() => $_clearField(5);

  /// The account balance in NanoPAC. For validator addresses, this field is zero.
  @$pb.TagNumber(6)
  $fixnum.Int64 get balance => $_getI64(5);
  @$pb.TagNumber(6)
  set balance($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBalance() => $_has(5);
  @$pb.TagNumber(6)
  void clearBalance() => $_clearField(6);

  /// The validator stake in NanoPAC. For non-validator addresses, this field is zero.
  @$pb.TagNumber(7)
  $fixnum.Int64 get stake => $_getI64(6);
  @$pb.TagNumber(7)
  set stake($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStake() => $_has(6);
  @$pb.TagNumber(7)
  void clearStake() => $_clearField(7);
}

/// Request message for generating a new wallet address.
class GetNewAddressRequest extends $pb.GeneratedMessage {
  factory GetNewAddressRequest({
    $core.String? walletName,
    AddressType? addressType,
    $core.String? label,
    $core.String? password,
  }) {
    final result = GetNewAddressRequest._();
    if (walletName != null) result.walletName = walletName;
    if (addressType != null) result.addressType = addressType;
    if (label != null) result.label = label;
    if (password != null) result.password = password;
    return result;
  }

  GetNewAddressRequest._();

  factory GetNewAddressRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNewAddressRequest()..mergeFromBuffer(data, registry);
  factory GetNewAddressRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNewAddressRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetNewAddressRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetNewAddressRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aE<AddressType>(2, _omitFieldNames ? '' : 'addressType',
        enumValues: AddressType.values)
    ..aOS(3, _omitFieldNames ? '' : 'label')
    ..aOS(4, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNewAddressRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNewAddressRequest copyWith(void Function(GetNewAddressRequest) updates) =>
      super.copyWith((message) => updates(message as GetNewAddressRequest))
          as GetNewAddressRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetNewAddressRequest() / GetNewAddressRequest.new instead')
  static GetNewAddressRequest create() => GetNewAddressRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetNewAddressRequest._();
  @$core.override
  GetNewAddressRequest createEmptyInstance() => GetNewAddressRequest._();
  @$core.pragma('dart2js:noInline')
  static GetNewAddressRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetNewAddressRequest>(
          GetNewAddressRequest.$_createMessage);
  static GetNewAddressRequest? _defaultInstance;

  /// The name of the wallet to generate a new address.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The type of address to generate.
  @$pb.TagNumber(2)
  AddressType get addressType => $_getN(1);
  @$pb.TagNumber(2)
  set addressType(AddressType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAddressType() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddressType() => $_clearField(2);

  /// A label for the new address.
  @$pb.TagNumber(3)
  $core.String get label => $_getSZ(2);
  @$pb.TagNumber(3)
  set label($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLabel() => $_clearField(3);

  /// Password for the new address. It's required when address_type is Ed25519 type.
  @$pb.TagNumber(4)
  $core.String get password => $_getSZ(3);
  @$pb.TagNumber(4)
  set password($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPassword() => $_has(3);
  @$pb.TagNumber(4)
  void clearPassword() => $_clearField(4);
}

/// Response message contains newly generated address information.
class GetNewAddressResponse extends $pb.GeneratedMessage {
  factory GetNewAddressResponse({
    $core.String? walletName,
    AddressInfo? addr,
  }) {
    final result = GetNewAddressResponse._();
    if (walletName != null) result.walletName = walletName;
    if (addr != null) result.addr = addr;
    return result;
  }

  GetNewAddressResponse._();

  factory GetNewAddressResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNewAddressResponse()..mergeFromBuffer(data, registry);
  factory GetNewAddressResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetNewAddressResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetNewAddressResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetNewAddressResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOM<AddressInfo>(2, _omitFieldNames ? '' : 'addr',
        subBuilder: AddressInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNewAddressResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetNewAddressResponse copyWith(
          void Function(GetNewAddressResponse) updates) =>
      super.copyWith((message) => updates(message as GetNewAddressResponse))
          as GetNewAddressResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetNewAddressResponse() / GetNewAddressResponse.new instead')
  static GetNewAddressResponse create() => GetNewAddressResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetNewAddressResponse._();
  @$core.override
  GetNewAddressResponse createEmptyInstance() => GetNewAddressResponse._();
  @$core.pragma('dart2js:noInline')
  static GetNewAddressResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetNewAddressResponse>(
          GetNewAddressResponse.$_createMessage);
  static GetNewAddressResponse? _defaultInstance;

  /// The name of the wallet where address was generated.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Detailed information about the new address.
  @$pb.TagNumber(2)
  AddressInfo get addr => $_getN(1);
  @$pb.TagNumber(2)
  set addr(AddressInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAddr() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddr() => $_clearField(2);
  @$pb.TagNumber(2)
  AddressInfo ensureAddr() => $_ensure(1);
}

/// Request message for restoring a wallet from mnemonic (seed phrase).
class RestoreWalletRequest extends $pb.GeneratedMessage {
  factory RestoreWalletRequest({
    $core.String? walletName,
    $core.String? mnemonic,
    $core.String? password,
  }) {
    final result = RestoreWalletRequest._();
    if (walletName != null) result.walletName = walletName;
    if (mnemonic != null) result.mnemonic = mnemonic;
    if (password != null) result.password = password;
    return result;
  }

  RestoreWalletRequest._();

  factory RestoreWalletRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreWalletRequest()..mergeFromBuffer(data, registry);
  factory RestoreWalletRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreWalletRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreWalletRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: RestoreWalletRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'mnemonic')
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreWalletRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreWalletRequest copyWith(void Function(RestoreWalletRequest) updates) =>
      super.copyWith((message) => updates(message as RestoreWalletRequest))
          as RestoreWalletRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RestoreWalletRequest() / RestoreWalletRequest.new instead')
  static RestoreWalletRequest create() => RestoreWalletRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestoreWalletRequest._();
  @$core.override
  RestoreWalletRequest createEmptyInstance() => RestoreWalletRequest._();
  @$core.pragma('dart2js:noInline')
  static RestoreWalletRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreWalletRequest>(
          RestoreWalletRequest.$_createMessage);
  static RestoreWalletRequest? _defaultInstance;

  /// The name for the restored wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The mnemonic (seed phrase) for wallet recovery.
  @$pb.TagNumber(2)
  $core.String get mnemonic => $_getSZ(1);
  @$pb.TagNumber(2)
  set mnemonic($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMnemonic() => $_has(1);
  @$pb.TagNumber(2)
  void clearMnemonic() => $_clearField(2);

  /// Password to secure the restored wallet.
  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);
}

/// Response message confirming wallet restoration.
class RestoreWalletResponse extends $pb.GeneratedMessage {
  factory RestoreWalletResponse({
    $core.String? walletName,
  }) {
    final result = RestoreWalletResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  RestoreWalletResponse._();

  factory RestoreWalletResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreWalletResponse()..mergeFromBuffer(data, registry);
  factory RestoreWalletResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreWalletResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreWalletResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: RestoreWalletResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreWalletResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreWalletResponse copyWith(
          void Function(RestoreWalletResponse) updates) =>
      super.copyWith((message) => updates(message as RestoreWalletResponse))
          as RestoreWalletResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RestoreWalletResponse() / RestoreWalletResponse.new instead')
  static RestoreWalletResponse create() => RestoreWalletResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestoreWalletResponse._();
  @$core.override
  RestoreWalletResponse createEmptyInstance() => RestoreWalletResponse._();
  @$core.pragma('dart2js:noInline')
  static RestoreWalletResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreWalletResponse>(
          RestoreWalletResponse.$_createMessage);
  static RestoreWalletResponse? _defaultInstance;

  /// The name of the restored wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Request message for migrating a legacy JSON wallet to the SQLite format.
class MigrateWalletRequest extends $pb.GeneratedMessage {
  factory MigrateWalletRequest({
    $core.String? walletName,
  }) {
    final result = MigrateWalletRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  MigrateWalletRequest._();

  factory MigrateWalletRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MigrateWalletRequest()..mergeFromBuffer(data, registry);
  factory MigrateWalletRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MigrateWalletRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MigrateWalletRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: MigrateWalletRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MigrateWalletRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MigrateWalletRequest copyWith(void Function(MigrateWalletRequest) updates) =>
      super.copyWith((message) => updates(message as MigrateWalletRequest))
          as MigrateWalletRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MigrateWalletRequest() / MigrateWalletRequest.new instead')
  static MigrateWalletRequest create() => MigrateWalletRequest._();
  static $pb.GeneratedMessage $_createMessage() => MigrateWalletRequest._();
  @$core.override
  MigrateWalletRequest createEmptyInstance() => MigrateWalletRequest._();
  @$core.pragma('dart2js:noInline')
  static MigrateWalletRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MigrateWalletRequest>(
          MigrateWalletRequest.$_createMessage);
  static MigrateWalletRequest? _defaultInstance;

  /// The name of the wallet to migrate.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message confirming wallet migration.
class MigrateWalletResponse extends $pb.GeneratedMessage {
  factory MigrateWalletResponse({
    $core.String? walletName,
  }) {
    final result = MigrateWalletResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  MigrateWalletResponse._();

  factory MigrateWalletResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MigrateWalletResponse()..mergeFromBuffer(data, registry);
  factory MigrateWalletResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MigrateWalletResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MigrateWalletResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: MigrateWalletResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MigrateWalletResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MigrateWalletResponse copyWith(
          void Function(MigrateWalletResponse) updates) =>
      super.copyWith((message) => updates(message as MigrateWalletResponse))
          as MigrateWalletResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MigrateWalletResponse() / MigrateWalletResponse.new instead')
  static MigrateWalletResponse create() => MigrateWalletResponse._();
  static $pb.GeneratedMessage $_createMessage() => MigrateWalletResponse._();
  @$core.override
  MigrateWalletResponse createEmptyInstance() => MigrateWalletResponse._();
  @$core.pragma('dart2js:noInline')
  static MigrateWalletResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MigrateWalletResponse>(
          MigrateWalletResponse.$_createMessage);
  static MigrateWalletResponse? _defaultInstance;

  /// The name of the migrated wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Request message for creating a new wallet.
class CreateWalletRequest extends $pb.GeneratedMessage {
  factory CreateWalletRequest({
    $core.String? walletName,
    $core.String? password,
  }) {
    final result = CreateWalletRequest._();
    if (walletName != null) result.walletName = walletName;
    if (password != null) result.password = password;
    return result;
  }

  CreateWalletRequest._();

  factory CreateWalletRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWalletRequest()..mergeFromBuffer(data, registry);
  factory CreateWalletRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWalletRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWalletRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: CreateWalletRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWalletRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWalletRequest copyWith(void Function(CreateWalletRequest) updates) =>
      super.copyWith((message) => updates(message as CreateWalletRequest))
          as CreateWalletRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateWalletRequest() / CreateWalletRequest.new instead')
  static CreateWalletRequest create() => CreateWalletRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateWalletRequest._();
  @$core.override
  CreateWalletRequest createEmptyInstance() => CreateWalletRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateWalletRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWalletRequest>(
          CreateWalletRequest.$_createMessage);
  static CreateWalletRequest? _defaultInstance;

  /// The name for the new wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Password to secure the new wallet.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);
}

/// Response message contains wallet recovery mnemonic (seed phrase).
class CreateWalletResponse extends $pb.GeneratedMessage {
  factory CreateWalletResponse({
    $core.String? walletName,
    $core.String? mnemonic,
  }) {
    final result = CreateWalletResponse._();
    if (walletName != null) result.walletName = walletName;
    if (mnemonic != null) result.mnemonic = mnemonic;
    return result;
  }

  CreateWalletResponse._();

  factory CreateWalletResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWalletResponse()..mergeFromBuffer(data, registry);
  factory CreateWalletResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWalletResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWalletResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: CreateWalletResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'mnemonic')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWalletResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWalletResponse copyWith(void Function(CreateWalletResponse) updates) =>
      super.copyWith((message) => updates(message as CreateWalletResponse))
          as CreateWalletResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWalletResponse() / CreateWalletResponse.new instead')
  static CreateWalletResponse create() => CreateWalletResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateWalletResponse._();
  @$core.override
  CreateWalletResponse createEmptyInstance() => CreateWalletResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateWalletResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWalletResponse>(
          CreateWalletResponse.$_createMessage);
  static CreateWalletResponse? _defaultInstance;

  /// The name for the new wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The mnemonic (seed phrase) for wallet recovery.
  @$pb.TagNumber(2)
  $core.String get mnemonic => $_getSZ(1);
  @$pb.TagNumber(2)
  set mnemonic($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMnemonic() => $_has(1);
  @$pb.TagNumber(2)
  void clearMnemonic() => $_clearField(2);
}

/// Request message for loading an existing wallet.
/// Deprecated: It will be removed in a future version.
class LoadWalletRequest extends $pb.GeneratedMessage {
  factory LoadWalletRequest({
    $core.String? walletName,
  }) {
    final result = LoadWalletRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  LoadWalletRequest._();

  factory LoadWalletRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoadWalletRequest()..mergeFromBuffer(data, registry);
  factory LoadWalletRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoadWalletRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoadWalletRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: LoadWalletRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadWalletRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadWalletRequest copyWith(void Function(LoadWalletRequest) updates) =>
      super.copyWith((message) => updates(message as LoadWalletRequest))
          as LoadWalletRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LoadWalletRequest() / LoadWalletRequest.new instead')
  static LoadWalletRequest create() => LoadWalletRequest._();
  static $pb.GeneratedMessage $_createMessage() => LoadWalletRequest._();
  @$core.override
  LoadWalletRequest createEmptyInstance() => LoadWalletRequest._();
  @$core.pragma('dart2js:noInline')
  static LoadWalletRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LoadWalletRequest>(
          LoadWalletRequest.$_createMessage);
  static LoadWalletRequest? _defaultInstance;

  /// The name of the wallet to load.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message confirming wallet loaded.
/// Deprecated: It will be removed in a future version.
class LoadWalletResponse extends $pb.GeneratedMessage {
  factory LoadWalletResponse({
    $core.String? walletName,
  }) {
    final result = LoadWalletResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  LoadWalletResponse._();

  factory LoadWalletResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoadWalletResponse()..mergeFromBuffer(data, registry);
  factory LoadWalletResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoadWalletResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoadWalletResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: LoadWalletResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadWalletResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadWalletResponse copyWith(void Function(LoadWalletResponse) updates) =>
      super.copyWith((message) => updates(message as LoadWalletResponse))
          as LoadWalletResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LoadWalletResponse() / LoadWalletResponse.new instead')
  static LoadWalletResponse create() => LoadWalletResponse._();
  static $pb.GeneratedMessage $_createMessage() => LoadWalletResponse._();
  @$core.override
  LoadWalletResponse createEmptyInstance() => LoadWalletResponse._();
  @$core.pragma('dart2js:noInline')
  static LoadWalletResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoadWalletResponse>(
          LoadWalletResponse.$_createMessage);
  static LoadWalletResponse? _defaultInstance;

  /// The name of the loaded wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Request message for unloading a wallet.
/// Deprecated: It will be removed in a future version.
class UnloadWalletRequest extends $pb.GeneratedMessage {
  factory UnloadWalletRequest({
    $core.String? walletName,
  }) {
    final result = UnloadWalletRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  UnloadWalletRequest._();

  factory UnloadWalletRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnloadWalletRequest()..mergeFromBuffer(data, registry);
  factory UnloadWalletRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnloadWalletRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnloadWalletRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: UnloadWalletRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnloadWalletRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnloadWalletRequest copyWith(void Function(UnloadWalletRequest) updates) =>
      super.copyWith((message) => updates(message as UnloadWalletRequest))
          as UnloadWalletRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UnloadWalletRequest() / UnloadWalletRequest.new instead')
  static UnloadWalletRequest create() => UnloadWalletRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnloadWalletRequest._();
  @$core.override
  UnloadWalletRequest createEmptyInstance() => UnloadWalletRequest._();
  @$core.pragma('dart2js:noInline')
  static UnloadWalletRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnloadWalletRequest>(
          UnloadWalletRequest.$_createMessage);
  static UnloadWalletRequest? _defaultInstance;

  /// The name of the wallet to unload.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message confirming wallet unloading.
/// Deprecated: It will be removed in a future version.
class UnloadWalletResponse extends $pb.GeneratedMessage {
  factory UnloadWalletResponse({
    $core.String? walletName,
  }) {
    final result = UnloadWalletResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  UnloadWalletResponse._();

  factory UnloadWalletResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnloadWalletResponse()..mergeFromBuffer(data, registry);
  factory UnloadWalletResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnloadWalletResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnloadWalletResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: UnloadWalletResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnloadWalletResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnloadWalletResponse copyWith(void Function(UnloadWalletResponse) updates) =>
      super.copyWith((message) => updates(message as UnloadWalletResponse))
          as UnloadWalletResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnloadWalletResponse() / UnloadWalletResponse.new instead')
  static UnloadWalletResponse create() => UnloadWalletResponse._();
  static $pb.GeneratedMessage $_createMessage() => UnloadWalletResponse._();
  @$core.override
  UnloadWalletResponse createEmptyInstance() => UnloadWalletResponse._();
  @$core.pragma('dart2js:noInline')
  static UnloadWalletResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnloadWalletResponse>(
          UnloadWalletResponse.$_createMessage);
  static UnloadWalletResponse? _defaultInstance;

  /// The name of the unloaded wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Request message for obtaining the validator address associated with a public key.
class GetValidatorAddressRequest extends $pb.GeneratedMessage {
  factory GetValidatorAddressRequest({
    $core.String? publicKey,
  }) {
    final result = GetValidatorAddressRequest._();
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  GetValidatorAddressRequest._();

  factory GetValidatorAddressRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetValidatorAddressRequest()..mergeFromBuffer(data, registry);
  factory GetValidatorAddressRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetValidatorAddressRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetValidatorAddressRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetValidatorAddressRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'publicKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetValidatorAddressRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetValidatorAddressRequest copyWith(
          void Function(GetValidatorAddressRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetValidatorAddressRequest))
          as GetValidatorAddressRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetValidatorAddressRequest() / GetValidatorAddressRequest.new instead')
  static GetValidatorAddressRequest create() => GetValidatorAddressRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetValidatorAddressRequest._();
  @$core.override
  GetValidatorAddressRequest createEmptyInstance() =>
      GetValidatorAddressRequest._();
  @$core.pragma('dart2js:noInline')
  static GetValidatorAddressRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetValidatorAddressRequest>(
          GetValidatorAddressRequest.$_createMessage);
  static GetValidatorAddressRequest? _defaultInstance;

  /// The public key of the validator.
  @$pb.TagNumber(1)
  $core.String get publicKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set publicKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPublicKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPublicKey() => $_clearField(1);
}

/// Response message containing the validator address corresponding to a public key.
class GetValidatorAddressResponse extends $pb.GeneratedMessage {
  factory GetValidatorAddressResponse({
    $core.String? address,
  }) {
    final result = GetValidatorAddressResponse._();
    if (address != null) result.address = address;
    return result;
  }

  GetValidatorAddressResponse._();

  factory GetValidatorAddressResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetValidatorAddressResponse()..mergeFromBuffer(data, registry);
  factory GetValidatorAddressResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetValidatorAddressResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetValidatorAddressResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetValidatorAddressResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetValidatorAddressResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetValidatorAddressResponse copyWith(
          void Function(GetValidatorAddressResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetValidatorAddressResponse))
          as GetValidatorAddressResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetValidatorAddressResponse() / GetValidatorAddressResponse.new instead')
  static GetValidatorAddressResponse create() =>
      GetValidatorAddressResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetValidatorAddressResponse._();
  @$core.override
  GetValidatorAddressResponse createEmptyInstance() =>
      GetValidatorAddressResponse._();
  @$core.pragma('dart2js:noInline')
  static GetValidatorAddressResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetValidatorAddressResponse>(
          GetValidatorAddressResponse.$_createMessage);
  static GetValidatorAddressResponse? _defaultInstance;

  /// The validator address associated with the public key.
  @$pb.TagNumber(1)
  $core.String get address => $_getSZ(0);
  @$pb.TagNumber(1)
  set address($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearAddress() => $_clearField(1);
}

/// Request message for signing a raw transaction.
class SignRawTransactionRequest extends $pb.GeneratedMessage {
  factory SignRawTransactionRequest({
    $core.String? walletName,
    $core.String? rawTransaction,
    $core.String? password,
  }) {
    final result = SignRawTransactionRequest._();
    if (walletName != null) result.walletName = walletName;
    if (rawTransaction != null) result.rawTransaction = rawTransaction;
    if (password != null) result.password = password;
    return result;
  }

  SignRawTransactionRequest._();

  factory SignRawTransactionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignRawTransactionRequest()..mergeFromBuffer(data, registry);
  factory SignRawTransactionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignRawTransactionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignRawTransactionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SignRawTransactionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'rawTransaction')
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignRawTransactionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignRawTransactionRequest copyWith(
          void Function(SignRawTransactionRequest) updates) =>
      super.copyWith((message) => updates(message as SignRawTransactionRequest))
          as SignRawTransactionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignRawTransactionRequest() / SignRawTransactionRequest.new instead')
  static SignRawTransactionRequest create() => SignRawTransactionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SignRawTransactionRequest._();
  @$core.override
  SignRawTransactionRequest createEmptyInstance() =>
      SignRawTransactionRequest._();
  @$core.pragma('dart2js:noInline')
  static SignRawTransactionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignRawTransactionRequest>(
          SignRawTransactionRequest.$_createMessage);
  static SignRawTransactionRequest? _defaultInstance;

  /// The name of the wallet used for signing.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The raw transaction data to be signed.
  @$pb.TagNumber(2)
  $core.String get rawTransaction => $_getSZ(1);
  @$pb.TagNumber(2)
  set rawTransaction($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRawTransaction() => $_has(1);
  @$pb.TagNumber(2)
  void clearRawTransaction() => $_clearField(2);

  /// Wallet password required for signing.
  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);
}

/// Response message contains the transaction ID and signed raw transaction.
class SignRawTransactionResponse extends $pb.GeneratedMessage {
  factory SignRawTransactionResponse({
    $core.String? transactionId,
    $core.String? signedRawTransaction,
  }) {
    final result = SignRawTransactionResponse._();
    if (transactionId != null) result.transactionId = transactionId;
    if (signedRawTransaction != null)
      result.signedRawTransaction = signedRawTransaction;
    return result;
  }

  SignRawTransactionResponse._();

  factory SignRawTransactionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignRawTransactionResponse()..mergeFromBuffer(data, registry);
  factory SignRawTransactionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignRawTransactionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignRawTransactionResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SignRawTransactionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transactionId')
    ..aOS(2, _omitFieldNames ? '' : 'signedRawTransaction')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignRawTransactionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignRawTransactionResponse copyWith(
          void Function(SignRawTransactionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SignRawTransactionResponse))
          as SignRawTransactionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignRawTransactionResponse() / SignRawTransactionResponse.new instead')
  static SignRawTransactionResponse create() => SignRawTransactionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SignRawTransactionResponse._();
  @$core.override
  SignRawTransactionResponse createEmptyInstance() =>
      SignRawTransactionResponse._();
  @$core.pragma('dart2js:noInline')
  static SignRawTransactionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignRawTransactionResponse>(
          SignRawTransactionResponse.$_createMessage);
  static SignRawTransactionResponse? _defaultInstance;

  /// The ID of the signed transaction.
  @$pb.TagNumber(1)
  $core.String get transactionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transactionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransactionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransactionId() => $_clearField(1);

  /// The signed raw transaction data.
  @$pb.TagNumber(2)
  $core.String get signedRawTransaction => $_getSZ(1);
  @$pb.TagNumber(2)
  set signedRawTransaction($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSignedRawTransaction() => $_has(1);
  @$pb.TagNumber(2)
  void clearSignedRawTransaction() => $_clearField(2);
}

/// Request message for obtaining the total available balance of a wallet.
class GetTotalBalanceRequest extends $pb.GeneratedMessage {
  factory GetTotalBalanceRequest({
    $core.String? walletName,
  }) {
    final result = GetTotalBalanceRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  GetTotalBalanceRequest._();

  factory GetTotalBalanceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalBalanceRequest()..mergeFromBuffer(data, registry);
  factory GetTotalBalanceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalBalanceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTotalBalanceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetTotalBalanceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalBalanceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalBalanceRequest copyWith(
          void Function(GetTotalBalanceRequest) updates) =>
      super.copyWith((message) => updates(message as GetTotalBalanceRequest))
          as GetTotalBalanceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTotalBalanceRequest() / GetTotalBalanceRequest.new instead')
  static GetTotalBalanceRequest create() => GetTotalBalanceRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetTotalBalanceRequest._();
  @$core.override
  GetTotalBalanceRequest createEmptyInstance() => GetTotalBalanceRequest._();
  @$core.pragma('dart2js:noInline')
  static GetTotalBalanceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTotalBalanceRequest>(
          GetTotalBalanceRequest.$_createMessage);
  static GetTotalBalanceRequest? _defaultInstance;

  /// The name of the wallet to get the total balance.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message contains the total available balance of the wallet.
class GetTotalBalanceResponse extends $pb.GeneratedMessage {
  factory GetTotalBalanceResponse({
    $core.String? walletName,
    $fixnum.Int64? totalBalance,
  }) {
    final result = GetTotalBalanceResponse._();
    if (walletName != null) result.walletName = walletName;
    if (totalBalance != null) result.totalBalance = totalBalance;
    return result;
  }

  GetTotalBalanceResponse._();

  factory GetTotalBalanceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalBalanceResponse()..mergeFromBuffer(data, registry);
  factory GetTotalBalanceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalBalanceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTotalBalanceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetTotalBalanceResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aInt64(2, _omitFieldNames ? '' : 'totalBalance')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalBalanceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalBalanceResponse copyWith(
          void Function(GetTotalBalanceResponse) updates) =>
      super.copyWith((message) => updates(message as GetTotalBalanceResponse))
          as GetTotalBalanceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTotalBalanceResponse() / GetTotalBalanceResponse.new instead')
  static GetTotalBalanceResponse create() => GetTotalBalanceResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetTotalBalanceResponse._();
  @$core.override
  GetTotalBalanceResponse createEmptyInstance() => GetTotalBalanceResponse._();
  @$core.pragma('dart2js:noInline')
  static GetTotalBalanceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTotalBalanceResponse>(
          GetTotalBalanceResponse.$_createMessage);
  static GetTotalBalanceResponse? _defaultInstance;

  /// The name of the queried wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The total balance of the wallet in NanoPAC.
  @$pb.TagNumber(2)
  $fixnum.Int64 get totalBalance => $_getI64(1);
  @$pb.TagNumber(2)
  set totalBalance($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalBalance() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalBalance() => $_clearField(2);
}

/// Request message to sign an arbitrary message.
class SignMessageRequest extends $pb.GeneratedMessage {
  factory SignMessageRequest({
    $core.String? walletName,
    $core.String? password,
    $core.String? address,
    $core.String? message,
  }) {
    final result = SignMessageRequest._();
    if (walletName != null) result.walletName = walletName;
    if (password != null) result.password = password;
    if (address != null) result.address = address;
    if (message != null) result.message = message;
    return result;
  }

  SignMessageRequest._();

  factory SignMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignMessageRequest()..mergeFromBuffer(data, registry);
  factory SignMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignMessageRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SignMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOS(3, _omitFieldNames ? '' : 'address')
    ..aOS(4, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignMessageRequest copyWith(void Function(SignMessageRequest) updates) =>
      super.copyWith((message) => updates(message as SignMessageRequest))
          as SignMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SignMessageRequest() / SignMessageRequest.new instead')
  static SignMessageRequest create() => SignMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignMessageRequest._();
  @$core.override
  SignMessageRequest createEmptyInstance() => SignMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static SignMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignMessageRequest>(
          SignMessageRequest.$_createMessage);
  static SignMessageRequest? _defaultInstance;

  /// The name of the wallet to sign with.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Wallet password required for signing.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  /// The address whose private key should be used for signing the message.
  @$pb.TagNumber(3)
  $core.String get address => $_getSZ(2);
  @$pb.TagNumber(3)
  set address($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearAddress() => $_clearField(3);

  /// The arbitrary message to be signed.
  @$pb.TagNumber(4)
  $core.String get message => $_getSZ(3);
  @$pb.TagNumber(4)
  set message($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearMessage() => $_clearField(4);
}

/// Response message contains message signature.
class SignMessageResponse extends $pb.GeneratedMessage {
  factory SignMessageResponse({
    $core.String? signature,
  }) {
    final result = SignMessageResponse._();
    if (signature != null) result.signature = signature;
    return result;
  }

  SignMessageResponse._();

  factory SignMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignMessageResponse()..mergeFromBuffer(data, registry);
  factory SignMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignMessageResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SignMessageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'signature')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignMessageResponse copyWith(void Function(SignMessageResponse) updates) =>
      super.copyWith((message) => updates(message as SignMessageResponse))
          as SignMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SignMessageResponse() / SignMessageResponse.new instead')
  static SignMessageResponse create() => SignMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignMessageResponse._();
  @$core.override
  SignMessageResponse createEmptyInstance() => SignMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static SignMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignMessageResponse>(
          SignMessageResponse.$_createMessage);
  static SignMessageResponse? _defaultInstance;

  /// The signature in hexadecimal format.
  @$pb.TagNumber(1)
  $core.String get signature => $_getSZ(0);
  @$pb.TagNumber(1)
  set signature($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSignature() => $_has(0);
  @$pb.TagNumber(1)
  void clearSignature() => $_clearField(1);
}

/// Request message for obtaining the total stake of a wallet.
class GetTotalStakeRequest extends $pb.GeneratedMessage {
  factory GetTotalStakeRequest({
    $core.String? walletName,
  }) {
    final result = GetTotalStakeRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  GetTotalStakeRequest._();

  factory GetTotalStakeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalStakeRequest()..mergeFromBuffer(data, registry);
  factory GetTotalStakeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalStakeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTotalStakeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetTotalStakeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalStakeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalStakeRequest copyWith(void Function(GetTotalStakeRequest) updates) =>
      super.copyWith((message) => updates(message as GetTotalStakeRequest))
          as GetTotalStakeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTotalStakeRequest() / GetTotalStakeRequest.new instead')
  static GetTotalStakeRequest create() => GetTotalStakeRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetTotalStakeRequest._();
  @$core.override
  GetTotalStakeRequest createEmptyInstance() => GetTotalStakeRequest._();
  @$core.pragma('dart2js:noInline')
  static GetTotalStakeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTotalStakeRequest>(
          GetTotalStakeRequest.$_createMessage);
  static GetTotalStakeRequest? _defaultInstance;

  /// The name of the wallet to get the total stake.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message contains the total stake of the wallet.
class GetTotalStakeResponse extends $pb.GeneratedMessage {
  factory GetTotalStakeResponse({
    $core.String? walletName,
    $fixnum.Int64? totalStake,
  }) {
    final result = GetTotalStakeResponse._();
    if (walletName != null) result.walletName = walletName;
    if (totalStake != null) result.totalStake = totalStake;
    return result;
  }

  GetTotalStakeResponse._();

  factory GetTotalStakeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalStakeResponse()..mergeFromBuffer(data, registry);
  factory GetTotalStakeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTotalStakeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTotalStakeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetTotalStakeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aInt64(2, _omitFieldNames ? '' : 'totalStake')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalStakeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTotalStakeResponse copyWith(
          void Function(GetTotalStakeResponse) updates) =>
      super.copyWith((message) => updates(message as GetTotalStakeResponse))
          as GetTotalStakeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTotalStakeResponse() / GetTotalStakeResponse.new instead')
  static GetTotalStakeResponse create() => GetTotalStakeResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetTotalStakeResponse._();
  @$core.override
  GetTotalStakeResponse createEmptyInstance() => GetTotalStakeResponse._();
  @$core.pragma('dart2js:noInline')
  static GetTotalStakeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTotalStakeResponse>(
          GetTotalStakeResponse.$_createMessage);
  static GetTotalStakeResponse? _defaultInstance;

  /// The name of the queried wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The total stake amount in NanoPAC.
  @$pb.TagNumber(2)
  $fixnum.Int64 get totalStake => $_getI64(1);
  @$pb.TagNumber(2)
  set totalStake($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalStake() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalStake() => $_clearField(2);
}

/// Request message for getting address information.
class GetAddressInfoRequest extends $pb.GeneratedMessage {
  factory GetAddressInfoRequest({
    $core.String? walletName,
    $core.String? address,
  }) {
    final result = GetAddressInfoRequest._();
    if (walletName != null) result.walletName = walletName;
    if (address != null) result.address = address;
    return result;
  }

  GetAddressInfoRequest._();

  factory GetAddressInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAddressInfoRequest()..mergeFromBuffer(data, registry);
  factory GetAddressInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAddressInfoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAddressInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetAddressInfoRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAddressInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAddressInfoRequest copyWith(
          void Function(GetAddressInfoRequest) updates) =>
      super.copyWith((message) => updates(message as GetAddressInfoRequest))
          as GetAddressInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetAddressInfoRequest() / GetAddressInfoRequest.new instead')
  static GetAddressInfoRequest create() => GetAddressInfoRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetAddressInfoRequest._();
  @$core.override
  GetAddressInfoRequest createEmptyInstance() => GetAddressInfoRequest._();
  @$core.pragma('dart2js:noInline')
  static GetAddressInfoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetAddressInfoRequest>(
          GetAddressInfoRequest.$_createMessage);
  static GetAddressInfoRequest? _defaultInstance;

  /// The name of the wallet containing the address.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The address to query.
  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);
}

/// Response message contains address details.
class GetAddressInfoResponse extends $pb.GeneratedMessage {
  factory GetAddressInfoResponse({
    $core.String? walletName,
    AddressInfo? addr,
  }) {
    final result = GetAddressInfoResponse._();
    if (walletName != null) result.walletName = walletName;
    if (addr != null) result.addr = addr;
    return result;
  }

  GetAddressInfoResponse._();

  factory GetAddressInfoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAddressInfoResponse()..mergeFromBuffer(data, registry);
  factory GetAddressInfoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetAddressInfoResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetAddressInfoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetAddressInfoResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOM<AddressInfo>(2, _omitFieldNames ? '' : 'addr',
        subBuilder: AddressInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAddressInfoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetAddressInfoResponse copyWith(
          void Function(GetAddressInfoResponse) updates) =>
      super.copyWith((message) => updates(message as GetAddressInfoResponse))
          as GetAddressInfoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetAddressInfoResponse() / GetAddressInfoResponse.new instead')
  static GetAddressInfoResponse create() => GetAddressInfoResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetAddressInfoResponse._();
  @$core.override
  GetAddressInfoResponse createEmptyInstance() => GetAddressInfoResponse._();
  @$core.pragma('dart2js:noInline')
  static GetAddressInfoResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetAddressInfoResponse>(
          GetAddressInfoResponse.$_createMessage);
  static GetAddressInfoResponse? _defaultInstance;

  /// The name of the wallet containing the address.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Detailed information about the address.
  @$pb.TagNumber(2)
  AddressInfo get addr => $_getN(1);
  @$pb.TagNumber(2)
  set addr(AddressInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAddr() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddr() => $_clearField(2);
  @$pb.TagNumber(2)
  AddressInfo ensureAddr() => $_ensure(1);
}

/// Request message for setting address label.
class SetAddressLabelRequest extends $pb.GeneratedMessage {
  factory SetAddressLabelRequest({
    $core.String? walletName,
    $core.String? password,
    $core.String? address,
    $core.String? label,
  }) {
    final result = SetAddressLabelRequest._();
    if (walletName != null) result.walletName = walletName;
    if (password != null) result.password = password;
    if (address != null) result.address = address;
    if (label != null) result.label = label;
    return result;
  }

  SetAddressLabelRequest._();

  factory SetAddressLabelRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAddressLabelRequest()..mergeFromBuffer(data, registry);
  factory SetAddressLabelRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAddressLabelRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAddressLabelRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SetAddressLabelRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOS(3, _omitFieldNames ? '' : 'address')
    ..aOS(4, _omitFieldNames ? '' : 'label')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAddressLabelRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAddressLabelRequest copyWith(
          void Function(SetAddressLabelRequest) updates) =>
      super.copyWith((message) => updates(message as SetAddressLabelRequest))
          as SetAddressLabelRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetAddressLabelRequest() / SetAddressLabelRequest.new instead')
  static SetAddressLabelRequest create() => SetAddressLabelRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetAddressLabelRequest._();
  @$core.override
  SetAddressLabelRequest createEmptyInstance() => SetAddressLabelRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAddressLabelRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetAddressLabelRequest>(
          SetAddressLabelRequest.$_createMessage);
  static SetAddressLabelRequest? _defaultInstance;

  /// The name of the wallet containing the address.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Wallet password required for modification.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  /// The address to label.
  @$pb.TagNumber(3)
  $core.String get address => $_getSZ(2);
  @$pb.TagNumber(3)
  set address($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearAddress() => $_clearField(3);

  /// The new label for the address.
  @$pb.TagNumber(4)
  $core.String get label => $_getSZ(3);
  @$pb.TagNumber(4)
  set label($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLabel() => $_has(3);
  @$pb.TagNumber(4)
  void clearLabel() => $_clearField(4);
}

/// Response message for updated address label.
class SetAddressLabelResponse extends $pb.GeneratedMessage {
  factory SetAddressLabelResponse({
    $core.String? walletName,
    $core.String? address,
    $core.String? label,
  }) {
    final result = SetAddressLabelResponse._();
    if (walletName != null) result.walletName = walletName;
    if (address != null) result.address = address;
    if (label != null) result.label = label;
    return result;
  }

  SetAddressLabelResponse._();

  factory SetAddressLabelResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAddressLabelResponse()..mergeFromBuffer(data, registry);
  factory SetAddressLabelResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAddressLabelResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAddressLabelResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SetAddressLabelResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..aOS(3, _omitFieldNames ? '' : 'label')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAddressLabelResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAddressLabelResponse copyWith(
          void Function(SetAddressLabelResponse) updates) =>
      super.copyWith((message) => updates(message as SetAddressLabelResponse))
          as SetAddressLabelResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetAddressLabelResponse() / SetAddressLabelResponse.new instead')
  static SetAddressLabelResponse create() => SetAddressLabelResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetAddressLabelResponse._();
  @$core.override
  SetAddressLabelResponse createEmptyInstance() => SetAddressLabelResponse._();
  @$core.pragma('dart2js:noInline')
  static SetAddressLabelResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetAddressLabelResponse>(
          SetAddressLabelResponse.$_createMessage);
  static SetAddressLabelResponse? _defaultInstance;

  /// The name of the wallet where the address label was updated.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The address where the label was updated.
  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);

  /// The new label for the address.
  @$pb.TagNumber(3)
  $core.String get label => $_getSZ(2);
  @$pb.TagNumber(3)
  set label($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLabel() => $_clearField(3);
}

/// Request message for listing wallets.
class ListWalletsRequest extends $pb.GeneratedMessage {
  factory ListWalletsRequest() => ListWalletsRequest._();

  ListWalletsRequest._();

  factory ListWalletsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWalletsRequest()..mergeFromBuffer(data, registry);
  factory ListWalletsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWalletsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWalletsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListWalletsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWalletsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWalletsRequest copyWith(void Function(ListWalletsRequest) updates) =>
      super.copyWith((message) => updates(message as ListWalletsRequest))
          as ListWalletsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListWalletsRequest() / ListWalletsRequest.new instead')
  static ListWalletsRequest create() => ListWalletsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListWalletsRequest._();
  @$core.override
  ListWalletsRequest createEmptyInstance() => ListWalletsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListWalletsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWalletsRequest>(
          ListWalletsRequest.$_createMessage);
  static ListWalletsRequest? _defaultInstance;
}

/// Response message contains wallet names.
class ListWalletsResponse extends $pb.GeneratedMessage {
  factory ListWalletsResponse({
    $core.Iterable<$core.String>? wallets,
  }) {
    final result = ListWalletsResponse._();
    if (wallets != null) result.wallets.addAll(wallets);
    return result;
  }

  ListWalletsResponse._();

  factory ListWalletsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWalletsResponse()..mergeFromBuffer(data, registry);
  factory ListWalletsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWalletsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWalletsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListWalletsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'wallets')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWalletsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWalletsResponse copyWith(void Function(ListWalletsResponse) updates) =>
      super.copyWith((message) => updates(message as ListWalletsResponse))
          as ListWalletsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListWalletsResponse() / ListWalletsResponse.new instead')
  static ListWalletsResponse create() => ListWalletsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListWalletsResponse._();
  @$core.override
  ListWalletsResponse createEmptyInstance() => ListWalletsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListWalletsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWalletsResponse>(
          ListWalletsResponse.$_createMessage);
  static ListWalletsResponse? _defaultInstance;

  /// Array of wallet names.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get wallets => $_getList(0);
}

/// Request message for getting wallet information.
class GetWalletInfoRequest extends $pb.GeneratedMessage {
  factory GetWalletInfoRequest({
    $core.String? walletName,
  }) {
    final result = GetWalletInfoRequest._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  GetWalletInfoRequest._();

  factory GetWalletInfoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWalletInfoRequest()..mergeFromBuffer(data, registry);
  factory GetWalletInfoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWalletInfoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWalletInfoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetWalletInfoRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWalletInfoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWalletInfoRequest copyWith(void Function(GetWalletInfoRequest) updates) =>
      super.copyWith((message) => updates(message as GetWalletInfoRequest))
          as GetWalletInfoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWalletInfoRequest() / GetWalletInfoRequest.new instead')
  static GetWalletInfoRequest create() => GetWalletInfoRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetWalletInfoRequest._();
  @$core.override
  GetWalletInfoRequest createEmptyInstance() => GetWalletInfoRequest._();
  @$core.pragma('dart2js:noInline')
  static GetWalletInfoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWalletInfoRequest>(
          GetWalletInfoRequest.$_createMessage);
  static GetWalletInfoRequest? _defaultInstance;

  /// The name of the wallet to query.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Response message contains wallet details.
class GetWalletInfoResponse extends $pb.GeneratedMessage {
  factory GetWalletInfoResponse({
    $core.String? walletName,
    $core.int? version,
    $core.String? network,
    $core.bool? encrypted,
    $core.String? uuid,
    $fixnum.Int64? createdAt,
    $fixnum.Int64? defaultFee,
    $core.String? driver,
    $core.String? path,
  }) {
    final result = GetWalletInfoResponse._();
    if (walletName != null) result.walletName = walletName;
    if (version != null) result.version = version;
    if (network != null) result.network = network;
    if (encrypted != null) result.encrypted = encrypted;
    if (uuid != null) result.uuid = uuid;
    if (createdAt != null) result.createdAt = createdAt;
    if (defaultFee != null) result.defaultFee = defaultFee;
    if (driver != null) result.driver = driver;
    if (path != null) result.path = path;
    return result;
  }

  GetWalletInfoResponse._();

  factory GetWalletInfoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWalletInfoResponse()..mergeFromBuffer(data, registry);
  factory GetWalletInfoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWalletInfoResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWalletInfoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetWalletInfoResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aI(2, _omitFieldNames ? '' : 'version')
    ..aOS(3, _omitFieldNames ? '' : 'network')
    ..aOB(4, _omitFieldNames ? '' : 'encrypted')
    ..aOS(5, _omitFieldNames ? '' : 'uuid')
    ..aInt64(6, _omitFieldNames ? '' : 'createdAt')
    ..aInt64(7, _omitFieldNames ? '' : 'defaultFee')
    ..aOS(8, _omitFieldNames ? '' : 'driver')
    ..aOS(9, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWalletInfoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWalletInfoResponse copyWith(
          void Function(GetWalletInfoResponse) updates) =>
      super.copyWith((message) => updates(message as GetWalletInfoResponse))
          as GetWalletInfoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWalletInfoResponse() / GetWalletInfoResponse.new instead')
  static GetWalletInfoResponse create() => GetWalletInfoResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetWalletInfoResponse._();
  @$core.override
  GetWalletInfoResponse createEmptyInstance() => GetWalletInfoResponse._();
  @$core.pragma('dart2js:noInline')
  static GetWalletInfoResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWalletInfoResponse>(
          GetWalletInfoResponse.$_createMessage);
  static GetWalletInfoResponse? _defaultInstance;

  /// The name of the wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The wallet format version.
  @$pb.TagNumber(2)
  $core.int get version => $_getIZ(1);
  @$pb.TagNumber(2)
  set version($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  /// The network the wallet is connected to (e.g., mainnet, testnet).
  @$pb.TagNumber(3)
  $core.String get network => $_getSZ(2);
  @$pb.TagNumber(3)
  set network($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNetwork() => $_has(2);
  @$pb.TagNumber(3)
  void clearNetwork() => $_clearField(3);

  /// Indicates if the wallet is encrypted.
  @$pb.TagNumber(4)
  $core.bool get encrypted => $_getBF(3);
  @$pb.TagNumber(4)
  set encrypted($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEncrypted() => $_has(3);
  @$pb.TagNumber(4)
  void clearEncrypted() => $_clearField(4);

  /// A unique identifier of the wallet.
  @$pb.TagNumber(5)
  $core.String get uuid => $_getSZ(4);
  @$pb.TagNumber(5)
  set uuid($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUuid() => $_has(4);
  @$pb.TagNumber(5)
  void clearUuid() => $_clearField(5);

  /// Unix timestamp of wallet creation.
  @$pb.TagNumber(6)
  $fixnum.Int64 get createdAt => $_getI64(5);
  @$pb.TagNumber(6)
  set createdAt($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedAt() => $_clearField(6);

  /// The default fee of the wallet.
  @$pb.TagNumber(7)
  $fixnum.Int64 get defaultFee => $_getI64(6);
  @$pb.TagNumber(7)
  set defaultFee($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDefaultFee() => $_has(6);
  @$pb.TagNumber(7)
  void clearDefaultFee() => $_clearField(7);

  /// The storage driver used by the wallet (e.g., SQLite, Legacy JSON ).
  @$pb.TagNumber(8)
  $core.String get driver => $_getSZ(7);
  @$pb.TagNumber(8)
  set driver($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDriver() => $_has(7);
  @$pb.TagNumber(8)
  void clearDriver() => $_clearField(8);

  /// Path to the wallet file or storage location.
  @$pb.TagNumber(9)
  $core.String get path => $_getSZ(8);
  @$pb.TagNumber(9)
  set path($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPath() => $_has(8);
  @$pb.TagNumber(9)
  void clearPath() => $_clearField(9);
}

/// Request message for listing wallet addresses.
class ListAddressesRequest extends $pb.GeneratedMessage {
  factory ListAddressesRequest({
    $core.String? walletName,
    $core.Iterable<AddressType>? addressTypes,
    $core.bool? includeBalance,
    $core.bool? includeStake,
  }) {
    final result = ListAddressesRequest._();
    if (walletName != null) result.walletName = walletName;
    if (addressTypes != null) result.addressTypes.addAll(addressTypes);
    if (includeBalance != null) result.includeBalance = includeBalance;
    if (includeStake != null) result.includeStake = includeStake;
    return result;
  }

  ListAddressesRequest._();

  factory ListAddressesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAddressesRequest()..mergeFromBuffer(data, registry);
  factory ListAddressesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAddressesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAddressesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListAddressesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..pc<AddressType>(
        2, _omitFieldNames ? '' : 'addressTypes', $pb.PbFieldType.KE,
        valueOf: AddressType.valueOf,
        enumValues: AddressType.values,
        defaultEnumValue: AddressType.ADDRESS_TYPE_TREASURY)
    ..aOB(3, _omitFieldNames ? '' : 'includeBalance')
    ..aOB(4, _omitFieldNames ? '' : 'includeStake')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAddressesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAddressesRequest copyWith(void Function(ListAddressesRequest) updates) =>
      super.copyWith((message) => updates(message as ListAddressesRequest))
          as ListAddressesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAddressesRequest() / ListAddressesRequest.new instead')
  static ListAddressesRequest create() => ListAddressesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListAddressesRequest._();
  @$core.override
  ListAddressesRequest createEmptyInstance() => ListAddressesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListAddressesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAddressesRequest>(
          ListAddressesRequest.$_createMessage);
  static ListAddressesRequest? _defaultInstance;

  /// The name of the queried wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Filter addresses by their types. If empty, all address types are included.
  @$pb.TagNumber(2)
  $pb.PbList<AddressType> get addressTypes => $_getList(1);

  /// Includes the balance of each address.
  @$pb.TagNumber(3)
  $core.bool get includeBalance => $_getBF(2);
  @$pb.TagNumber(3)
  set includeBalance($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIncludeBalance() => $_has(2);
  @$pb.TagNumber(3)
  void clearIncludeBalance() => $_clearField(3);

  /// Includes the stake of each address.
  @$pb.TagNumber(4)
  $core.bool get includeStake => $_getBF(3);
  @$pb.TagNumber(4)
  set includeStake($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIncludeStake() => $_has(3);
  @$pb.TagNumber(4)
  void clearIncludeStake() => $_clearField(4);
}

/// Response message contains wallet addresses.
class ListAddressesResponse extends $pb.GeneratedMessage {
  factory ListAddressesResponse({
    $core.String? walletName,
    $core.Iterable<AddressInfo>? addrs,
  }) {
    final result = ListAddressesResponse._();
    if (walletName != null) result.walletName = walletName;
    if (addrs != null) result.addrs.addAll(addrs);
    return result;
  }

  ListAddressesResponse._();

  factory ListAddressesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAddressesResponse()..mergeFromBuffer(data, registry);
  factory ListAddressesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAddressesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAddressesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListAddressesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..pPM<AddressInfo>(2, _omitFieldNames ? '' : 'addrs',
        subBuilder: AddressInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAddressesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAddressesResponse copyWith(
          void Function(ListAddressesResponse) updates) =>
      super.copyWith((message) => updates(message as ListAddressesResponse))
          as ListAddressesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAddressesResponse() / ListAddressesResponse.new instead')
  static ListAddressesResponse create() => ListAddressesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListAddressesResponse._();
  @$core.override
  ListAddressesResponse createEmptyInstance() => ListAddressesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListAddressesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAddressesResponse>(
          ListAddressesResponse.$_createMessage);
  static ListAddressesResponse? _defaultInstance;

  /// The name of the queried wallet.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// List of all addresses in the wallet with their details.
  @$pb.TagNumber(2)
  $pb.PbList<AddressInfo> get addrs => $_getList(1);
}

/// Request message for updating wallet password.
class UpdatePasswordRequest extends $pb.GeneratedMessage {
  factory UpdatePasswordRequest({
    $core.String? walletName,
    $core.String? oldPassword,
    $core.String? newPassword,
  }) {
    final result = UpdatePasswordRequest._();
    if (walletName != null) result.walletName = walletName;
    if (oldPassword != null) result.oldPassword = oldPassword;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  UpdatePasswordRequest._();

  factory UpdatePasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePasswordRequest()..mergeFromBuffer(data, registry);
  factory UpdatePasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdatePasswordRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: UpdatePasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'oldPassword')
    ..aOS(3, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePasswordRequest copyWith(
          void Function(UpdatePasswordRequest) updates) =>
      super.copyWith((message) => updates(message as UpdatePasswordRequest))
          as UpdatePasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdatePasswordRequest() / UpdatePasswordRequest.new instead')
  static UpdatePasswordRequest create() => UpdatePasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdatePasswordRequest._();
  @$core.override
  UpdatePasswordRequest createEmptyInstance() => UpdatePasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdatePasswordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdatePasswordRequest>(
          UpdatePasswordRequest.$_createMessage);
  static UpdatePasswordRequest? _defaultInstance;

  /// The name of the wallet whose password will be updated.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The current wallet password.
  @$pb.TagNumber(2)
  $core.String get oldPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set oldPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOldPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearOldPassword() => $_clearField(2);

  /// The new wallet password.
  @$pb.TagNumber(3)
  $core.String get newPassword => $_getSZ(2);
  @$pb.TagNumber(3)
  set newPassword($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewPassword() => $_clearField(3);
}

/// Response message confirming wallet password update.
class UpdatePasswordResponse extends $pb.GeneratedMessage {
  factory UpdatePasswordResponse({
    $core.String? walletName,
  }) {
    final result = UpdatePasswordResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  UpdatePasswordResponse._();

  factory UpdatePasswordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePasswordResponse()..mergeFromBuffer(data, registry);
  factory UpdatePasswordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdatePasswordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdatePasswordResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: UpdatePasswordResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePasswordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdatePasswordResponse copyWith(
          void Function(UpdatePasswordResponse) updates) =>
      super.copyWith((message) => updates(message as UpdatePasswordResponse))
          as UpdatePasswordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdatePasswordResponse() / UpdatePasswordResponse.new instead')
  static UpdatePasswordResponse create() => UpdatePasswordResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdatePasswordResponse._();
  @$core.override
  UpdatePasswordResponse createEmptyInstance() => UpdatePasswordResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdatePasswordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdatePasswordResponse>(
          UpdatePasswordResponse.$_createMessage);
  static UpdatePasswordResponse? _defaultInstance;

  /// The name of the wallet whose password was updated.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// WalletTransactionInfo contains information about a transaction in a wallet.
class WalletTransactionInfo extends $pb.GeneratedMessage {
  factory WalletTransactionInfo({
    $fixnum.Int64? no,
    $core.String? txId,
    $core.String? sender,
    $core.String? receiver,
    TxDirection? direction,
    $fixnum.Int64? amount,
    $fixnum.Int64? fee,
    $core.String? memo,
    TransactionStatus? status,
    $core.int? blockHeight,
    $0.PayloadType? payloadType,
    $core.List<$core.int>? data,
    $core.String? comment,
    $fixnum.Int64? createdAt,
    $fixnum.Int64? updatedAt,
    $core.int? blockTime,
  }) {
    final result = WalletTransactionInfo._();
    if (no != null) result.no = no;
    if (txId != null) result.txId = txId;
    if (sender != null) result.sender = sender;
    if (receiver != null) result.receiver = receiver;
    if (direction != null) result.direction = direction;
    if (amount != null) result.amount = amount;
    if (fee != null) result.fee = fee;
    if (memo != null) result.memo = memo;
    if (status != null) result.status = status;
    if (blockHeight != null) result.blockHeight = blockHeight;
    if (payloadType != null) result.payloadType = payloadType;
    if (data != null) result.data = data;
    if (comment != null) result.comment = comment;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (blockTime != null) result.blockTime = blockTime;
    return result;
  }

  WalletTransactionInfo._();

  factory WalletTransactionInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WalletTransactionInfo()..mergeFromBuffer(data, registry);
  factory WalletTransactionInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WalletTransactionInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WalletTransactionInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: WalletTransactionInfo.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'no')
    ..aOS(2, _omitFieldNames ? '' : 'txId')
    ..aOS(3, _omitFieldNames ? '' : 'sender')
    ..aOS(4, _omitFieldNames ? '' : 'receiver')
    ..aE<TxDirection>(5, _omitFieldNames ? '' : 'direction',
        enumValues: TxDirection.values)
    ..aInt64(6, _omitFieldNames ? '' : 'amount')
    ..aInt64(7, _omitFieldNames ? '' : 'fee')
    ..aOS(8, _omitFieldNames ? '' : 'memo')
    ..aE<TransactionStatus>(9, _omitFieldNames ? '' : 'status',
        enumValues: TransactionStatus.values)
    ..aI(10, _omitFieldNames ? '' : 'blockHeight',
        fieldType: $pb.PbFieldType.OU3)
    ..aE<$0.PayloadType>(11, _omitFieldNames ? '' : 'payloadType',
        enumValues: $0.PayloadType.values)
    ..a<$core.List<$core.int>>(
        12, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(13, _omitFieldNames ? '' : 'comment')
    ..aInt64(14, _omitFieldNames ? '' : 'createdAt')
    ..aInt64(15, _omitFieldNames ? '' : 'updatedAt')
    ..aI(16, _omitFieldNames ? '' : 'blockTime', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WalletTransactionInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WalletTransactionInfo copyWith(
          void Function(WalletTransactionInfo) updates) =>
      super.copyWith((message) => updates(message as WalletTransactionInfo))
          as WalletTransactionInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use WalletTransactionInfo() / WalletTransactionInfo.new instead')
  static WalletTransactionInfo create() => WalletTransactionInfo._();
  static $pb.GeneratedMessage $_createMessage() => WalletTransactionInfo._();
  @$core.override
  WalletTransactionInfo createEmptyInstance() => WalletTransactionInfo._();
  @$core.pragma('dart2js:noInline')
  static WalletTransactionInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WalletTransactionInfo>(
          WalletTransactionInfo.$_createMessage);
  static WalletTransactionInfo? _defaultInstance;

  /// A sequence number for the transaction in the wallet.
  @$pb.TagNumber(1)
  $fixnum.Int64 get no => $_getI64(0);
  @$pb.TagNumber(1)
  set no($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNo() => $_has(0);
  @$pb.TagNumber(1)
  void clearNo() => $_clearField(1);

  /// The unique ID of the transaction.
  @$pb.TagNumber(2)
  $core.String get txId => $_getSZ(1);
  @$pb.TagNumber(2)
  set txId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTxId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTxId() => $_clearField(2);

  /// The sender's address.
  @$pb.TagNumber(3)
  $core.String get sender => $_getSZ(2);
  @$pb.TagNumber(3)
  set sender($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSender() => $_has(2);
  @$pb.TagNumber(3)
  void clearSender() => $_clearField(3);

  /// The receiver's address.
  @$pb.TagNumber(4)
  $core.String get receiver => $_getSZ(3);
  @$pb.TagNumber(4)
  set receiver($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReceiver() => $_has(3);
  @$pb.TagNumber(4)
  void clearReceiver() => $_clearField(4);

  /// The direction of the transaction relative to the wallet.
  @$pb.TagNumber(5)
  TxDirection get direction => $_getN(4);
  @$pb.TagNumber(5)
  set direction(TxDirection value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDirection() => $_has(4);
  @$pb.TagNumber(5)
  void clearDirection() => $_clearField(5);

  /// The amount involved in the transaction in NanoPAC.
  @$pb.TagNumber(6)
  $fixnum.Int64 get amount => $_getI64(5);
  @$pb.TagNumber(6)
  set amount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAmount() => $_has(5);
  @$pb.TagNumber(6)
  void clearAmount() => $_clearField(6);

  /// The transaction fee in NanoPAC.
  @$pb.TagNumber(7)
  $fixnum.Int64 get fee => $_getI64(6);
  @$pb.TagNumber(7)
  set fee($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFee() => $_has(6);
  @$pb.TagNumber(7)
  void clearFee() => $_clearField(7);

  /// A memo string for the transaction.
  @$pb.TagNumber(8)
  $core.String get memo => $_getSZ(7);
  @$pb.TagNumber(8)
  set memo($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMemo() => $_has(7);
  @$pb.TagNumber(8)
  void clearMemo() => $_clearField(8);

  /// The current status of the transaction.
  @$pb.TagNumber(9)
  TransactionStatus get status => $_getN(8);
  @$pb.TagNumber(9)
  set status(TransactionStatus value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  /// The block height containing the transaction.
  @$pb.TagNumber(10)
  $core.int get blockHeight => $_getIZ(9);
  @$pb.TagNumber(10)
  set blockHeight($core.int value) => $_setUnsignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasBlockHeight() => $_has(9);
  @$pb.TagNumber(10)
  void clearBlockHeight() => $_clearField(10);

  /// The type of transaction payload.
  @$pb.TagNumber(11)
  $0.PayloadType get payloadType => $_getN(10);
  @$pb.TagNumber(11)
  set payloadType($0.PayloadType value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasPayloadType() => $_has(10);
  @$pb.TagNumber(11)
  void clearPayloadType() => $_clearField(11);

  /// The raw transaction data.
  @$pb.TagNumber(12)
  $core.List<$core.int> get data => $_getN(11);
  @$pb.TagNumber(12)
  set data($core.List<$core.int> value) => $_setBytes(11, value);
  @$pb.TagNumber(12)
  $core.bool hasData() => $_has(11);
  @$pb.TagNumber(12)
  void clearData() => $_clearField(12);

  /// A comment associated with the transaction in the wallet.
  @$pb.TagNumber(13)
  $core.String get comment => $_getSZ(12);
  @$pb.TagNumber(13)
  set comment($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasComment() => $_has(12);
  @$pb.TagNumber(13)
  void clearComment() => $_clearField(13);

  /// Unix timestamp of when the transaction was created.
  @$pb.TagNumber(14)
  $fixnum.Int64 get createdAt => $_getI64(13);
  @$pb.TagNumber(14)
  set createdAt($fixnum.Int64 value) => $_setInt64(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCreatedAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearCreatedAt() => $_clearField(14);

  /// Unix timestamp of when the transaction was last updated.
  @$pb.TagNumber(15)
  $fixnum.Int64 get updatedAt => $_getI64(14);
  @$pb.TagNumber(15)
  set updatedAt($fixnum.Int64 value) => $_setInt64(14, value);
  @$pb.TagNumber(15)
  $core.bool hasUpdatedAt() => $_has(14);
  @$pb.TagNumber(15)
  void clearUpdatedAt() => $_clearField(15);

  /// Unix timestamp of the confirming block, or zero if unknown or unconfirmed.
  @$pb.TagNumber(16)
  $core.int get blockTime => $_getIZ(15);
  @$pb.TagNumber(16)
  set blockTime($core.int value) => $_setUnsignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasBlockTime() => $_has(15);
  @$pb.TagNumber(16)
  void clearBlockTime() => $_clearField(16);
}

/// Request message for listing transactions of a wallet, optionally filtered by a specific address.
class ListTransactionsRequest extends $pb.GeneratedMessage {
  factory ListTransactionsRequest({
    $core.String? walletName,
    $core.String? address,
    TxDirection? direction,
    $core.int? count,
    $core.int? skip,
  }) {
    final result = ListTransactionsRequest._();
    if (walletName != null) result.walletName = walletName;
    if (address != null) result.address = address;
    if (direction != null) result.direction = direction;
    if (count != null) result.count = count;
    if (skip != null) result.skip = skip;
    return result;
  }

  ListTransactionsRequest._();

  factory ListTransactionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransactionsRequest()..mergeFromBuffer(data, registry);
  factory ListTransactionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransactionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTransactionsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListTransactionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..aE<TxDirection>(3, _omitFieldNames ? '' : 'direction',
        enumValues: TxDirection.values)
    ..aI(4, _omitFieldNames ? '' : 'count')
    ..aI(5, _omitFieldNames ? '' : 'skip')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransactionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransactionsRequest copyWith(
          void Function(ListTransactionsRequest) updates) =>
      super.copyWith((message) => updates(message as ListTransactionsRequest))
          as ListTransactionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTransactionsRequest() / ListTransactionsRequest.new instead')
  static ListTransactionsRequest create() => ListTransactionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListTransactionsRequest._();
  @$core.override
  ListTransactionsRequest createEmptyInstance() => ListTransactionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListTransactionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTransactionsRequest>(
          ListTransactionsRequest.$_createMessage);
  static ListTransactionsRequest? _defaultInstance;

  /// The name of the wallet to query transactions for.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Optional: The address to filter transactions.
  /// If empty or set to '*', transactions for all addresses in the wallet are included.
  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);

  /// Filter transactions by direction relative to the wallet.
  /// Defaults to any direction if not set.
  @$pb.TagNumber(3)
  TxDirection get direction => $_getN(2);
  @$pb.TagNumber(3)
  set direction(TxDirection value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasDirection() => $_has(2);
  @$pb.TagNumber(3)
  void clearDirection() => $_clearField(3);

  /// Optional: The maximum number of transactions to return.
  /// Defaults to 10 if not set.
  @$pb.TagNumber(4)
  $core.int get count => $_getIZ(3);
  @$pb.TagNumber(4)
  set count($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearCount() => $_clearField(4);

  /// Optional: The number of transactions to skip (for pagination).
  /// Defaults to 0 if not set.
  @$pb.TagNumber(5)
  $core.int get skip => $_getIZ(4);
  @$pb.TagNumber(5)
  set skip($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSkip() => $_has(4);
  @$pb.TagNumber(5)
  void clearSkip() => $_clearField(5);
}

/// Response message containing a list of transactions.
class ListTransactionsResponse extends $pb.GeneratedMessage {
  factory ListTransactionsResponse({
    $core.String? walletName,
    $core.Iterable<WalletTransactionInfo>? txs,
  }) {
    final result = ListTransactionsResponse._();
    if (walletName != null) result.walletName = walletName;
    if (txs != null) result.txs.addAll(txs);
    return result;
  }

  ListTransactionsResponse._();

  factory ListTransactionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransactionsResponse()..mergeFromBuffer(data, registry);
  factory ListTransactionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTransactionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTransactionsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: ListTransactionsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..pPM<WalletTransactionInfo>(2, _omitFieldNames ? '' : 'txs',
        subBuilder: WalletTransactionInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransactionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTransactionsResponse copyWith(
          void Function(ListTransactionsResponse) updates) =>
      super.copyWith((message) => updates(message as ListTransactionsResponse))
          as ListTransactionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTransactionsResponse() / ListTransactionsResponse.new instead')
  static ListTransactionsResponse create() => ListTransactionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListTransactionsResponse._();
  @$core.override
  ListTransactionsResponse createEmptyInstance() =>
      ListTransactionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListTransactionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTransactionsResponse>(
          ListTransactionsResponse.$_createMessage);
  static ListTransactionsResponse? _defaultInstance;

  /// The name of the wallet queried.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// List of transactions for the wallet, filtered by the specified address if provided.
  @$pb.TagNumber(2)
  $pb.PbList<WalletTransactionInfo> get txs => $_getList(1);
}

/// Request message for setting default fee.
class SetDefaultFeeRequest extends $pb.GeneratedMessage {
  factory SetDefaultFeeRequest({
    $core.String? walletName,
    $fixnum.Int64? amount,
  }) {
    final result = SetDefaultFeeRequest._();
    if (walletName != null) result.walletName = walletName;
    if (amount != null) result.amount = amount;
    return result;
  }

  SetDefaultFeeRequest._();

  factory SetDefaultFeeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDefaultFeeRequest()..mergeFromBuffer(data, registry);
  factory SetDefaultFeeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDefaultFeeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDefaultFeeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SetDefaultFeeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aInt64(2, _omitFieldNames ? '' : 'amount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDefaultFeeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDefaultFeeRequest copyWith(void Function(SetDefaultFeeRequest) updates) =>
      super.copyWith((message) => updates(message as SetDefaultFeeRequest))
          as SetDefaultFeeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDefaultFeeRequest() / SetDefaultFeeRequest.new instead')
  static SetDefaultFeeRequest create() => SetDefaultFeeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetDefaultFeeRequest._();
  @$core.override
  SetDefaultFeeRequest createEmptyInstance() => SetDefaultFeeRequest._();
  @$core.pragma('dart2js:noInline')
  static SetDefaultFeeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDefaultFeeRequest>(
          SetDefaultFeeRequest.$_createMessage);
  static SetDefaultFeeRequest? _defaultInstance;

  /// The name of the wallet to set the default fee.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// The default fee amount in NanoPAC.
  @$pb.TagNumber(2)
  $fixnum.Int64 get amount => $_getI64(1);
  @$pb.TagNumber(2)
  set amount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAmount() => $_has(1);
  @$pb.TagNumber(2)
  void clearAmount() => $_clearField(2);
}

/// Response message for updated default fee.
class SetDefaultFeeResponse extends $pb.GeneratedMessage {
  factory SetDefaultFeeResponse({
    $core.String? walletName,
  }) {
    final result = SetDefaultFeeResponse._();
    if (walletName != null) result.walletName = walletName;
    return result;
  }

  SetDefaultFeeResponse._();

  factory SetDefaultFeeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDefaultFeeResponse()..mergeFromBuffer(data, registry);
  factory SetDefaultFeeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDefaultFeeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDefaultFeeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: SetDefaultFeeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDefaultFeeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDefaultFeeResponse copyWith(
          void Function(SetDefaultFeeResponse) updates) =>
      super.copyWith((message) => updates(message as SetDefaultFeeResponse))
          as SetDefaultFeeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDefaultFeeResponse() / SetDefaultFeeResponse.new instead')
  static SetDefaultFeeResponse create() => SetDefaultFeeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetDefaultFeeResponse._();
  @$core.override
  SetDefaultFeeResponse createEmptyInstance() => SetDefaultFeeResponse._();
  @$core.pragma('dart2js:noInline')
  static SetDefaultFeeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDefaultFeeResponse>(
          SetDefaultFeeResponse.$_createMessage);
  static SetDefaultFeeResponse? _defaultInstance;

  /// The name of the wallet where the default fee was updated.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);
}

/// Request message for getting mnemonic.
class GetMnemonicRequest extends $pb.GeneratedMessage {
  factory GetMnemonicRequest({
    $core.String? walletName,
    $core.String? password,
  }) {
    final result = GetMnemonicRequest._();
    if (walletName != null) result.walletName = walletName;
    if (password != null) result.password = password;
    return result;
  }

  GetMnemonicRequest._();

  factory GetMnemonicRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMnemonicRequest()..mergeFromBuffer(data, registry);
  factory GetMnemonicRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMnemonicRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMnemonicRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetMnemonicRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMnemonicRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMnemonicRequest copyWith(void Function(GetMnemonicRequest) updates) =>
      super.copyWith((message) => updates(message as GetMnemonicRequest))
          as GetMnemonicRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetMnemonicRequest() / GetMnemonicRequest.new instead')
  static GetMnemonicRequest create() => GetMnemonicRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetMnemonicRequest._();
  @$core.override
  GetMnemonicRequest createEmptyInstance() => GetMnemonicRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMnemonicRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMnemonicRequest>(
          GetMnemonicRequest.$_createMessage);
  static GetMnemonicRequest? _defaultInstance;

  /// The name of the wallet to get the mnemonic.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Wallet password.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);
}

/// Response message contains mnemonic.
class GetMnemonicResponse extends $pb.GeneratedMessage {
  factory GetMnemonicResponse({
    $core.String? mnemonic,
  }) {
    final result = GetMnemonicResponse._();
    if (mnemonic != null) result.mnemonic = mnemonic;
    return result;
  }

  GetMnemonicResponse._();

  factory GetMnemonicResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMnemonicResponse()..mergeFromBuffer(data, registry);
  factory GetMnemonicResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMnemonicResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMnemonicResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetMnemonicResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mnemonic')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMnemonicResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMnemonicResponse copyWith(void Function(GetMnemonicResponse) updates) =>
      super.copyWith((message) => updates(message as GetMnemonicResponse))
          as GetMnemonicResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetMnemonicResponse() / GetMnemonicResponse.new instead')
  static GetMnemonicResponse create() => GetMnemonicResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetMnemonicResponse._();
  @$core.override
  GetMnemonicResponse createEmptyInstance() => GetMnemonicResponse._();
  @$core.pragma('dart2js:noInline')
  static GetMnemonicResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMnemonicResponse>(
          GetMnemonicResponse.$_createMessage);
  static GetMnemonicResponse? _defaultInstance;

  /// The mnemonic (seed phrase).
  @$pb.TagNumber(1)
  $core.String get mnemonic => $_getSZ(0);
  @$pb.TagNumber(1)
  set mnemonic($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMnemonic() => $_has(0);
  @$pb.TagNumber(1)
  void clearMnemonic() => $_clearField(1);
}

/// Request message for getting private key.
class GetPrivateKeyRequest extends $pb.GeneratedMessage {
  factory GetPrivateKeyRequest({
    $core.String? walletName,
    $core.String? password,
    $core.String? address,
  }) {
    final result = GetPrivateKeyRequest._();
    if (walletName != null) result.walletName = walletName;
    if (password != null) result.password = password;
    if (address != null) result.address = address;
    return result;
  }

  GetPrivateKeyRequest._();

  factory GetPrivateKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPrivateKeyRequest()..mergeFromBuffer(data, registry);
  factory GetPrivateKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPrivateKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPrivateKeyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetPrivateKeyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'walletName')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOS(3, _omitFieldNames ? '' : 'address')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPrivateKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPrivateKeyRequest copyWith(void Function(GetPrivateKeyRequest) updates) =>
      super.copyWith((message) => updates(message as GetPrivateKeyRequest))
          as GetPrivateKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPrivateKeyRequest() / GetPrivateKeyRequest.new instead')
  static GetPrivateKeyRequest create() => GetPrivateKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetPrivateKeyRequest._();
  @$core.override
  GetPrivateKeyRequest createEmptyInstance() => GetPrivateKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static GetPrivateKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPrivateKeyRequest>(
          GetPrivateKeyRequest.$_createMessage);
  static GetPrivateKeyRequest? _defaultInstance;

  /// The name of the wallet containing the address.
  @$pb.TagNumber(1)
  $core.String get walletName => $_getSZ(0);
  @$pb.TagNumber(1)
  set walletName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWalletName() => $_has(0);
  @$pb.TagNumber(1)
  void clearWalletName() => $_clearField(1);

  /// Wallet password.
  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  /// The address to get the private key.
  @$pb.TagNumber(3)
  $core.String get address => $_getSZ(2);
  @$pb.TagNumber(3)
  set address($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearAddress() => $_clearField(3);
}

/// Response message contains private key.
class GetPrivateKeyResponse extends $pb.GeneratedMessage {
  factory GetPrivateKeyResponse({
    $core.String? privateKey,
  }) {
    final result = GetPrivateKeyResponse._();
    if (privateKey != null) result.privateKey = privateKey;
    return result;
  }

  GetPrivateKeyResponse._();

  factory GetPrivateKeyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPrivateKeyResponse()..mergeFromBuffer(data, registry);
  factory GetPrivateKeyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetPrivateKeyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPrivateKeyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pactus'),
      createEmptyInstance: GetPrivateKeyResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'privateKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPrivateKeyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPrivateKeyResponse copyWith(
          void Function(GetPrivateKeyResponse) updates) =>
      super.copyWith((message) => updates(message as GetPrivateKeyResponse))
          as GetPrivateKeyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetPrivateKeyResponse() / GetPrivateKeyResponse.new instead')
  static GetPrivateKeyResponse create() => GetPrivateKeyResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetPrivateKeyResponse._();
  @$core.override
  GetPrivateKeyResponse createEmptyInstance() => GetPrivateKeyResponse._();
  @$core.pragma('dart2js:noInline')
  static GetPrivateKeyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPrivateKeyResponse>(
          GetPrivateKeyResponse.$_createMessage);
  static GetPrivateKeyResponse? _defaultInstance;

  /// The private key in hexadecimal format.
  @$pb.TagNumber(1)
  $core.String get privateKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set privateKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPrivateKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPrivateKey() => $_clearField(1);
}

/// Wallet service provides RPC methods for wallet management operations.
class WalletApi {
  final $pb.RpcClient _client;

  WalletApi(this._client);

  /// CreateWallet creates a new wallet with the specified parameters.
  $async.Future<CreateWalletResponse> createWallet(
          $pb.ClientContext? ctx, CreateWalletRequest request) =>
      _client.invoke<CreateWalletResponse>(
          ctx, 'Wallet', 'CreateWallet', request, CreateWalletResponse());

  /// RestoreWallet restores an existing wallet with the given mnemonic.
  $async.Future<RestoreWalletResponse> restoreWallet(
          $pb.ClientContext? ctx, RestoreWalletRequest request) =>
      _client.invoke<RestoreWalletResponse>(
          ctx, 'Wallet', 'RestoreWallet', request, RestoreWalletResponse());

  /// MigrateWallet migrates a legacy JSON wallet to the SQLite format in place.
  $async.Future<MigrateWalletResponse> migrateWallet(
          $pb.ClientContext? ctx, MigrateWalletRequest request) =>
      _client.invoke<MigrateWalletResponse>(
          ctx, 'Wallet', 'MigrateWallet', request, MigrateWalletResponse());

  /// LoadWallet loads an existing wallet with the given name.
  /// deprecated: It will be removed in a future version.
  $async.Future<LoadWalletResponse> loadWallet(
          $pb.ClientContext? ctx, LoadWalletRequest request) =>
      _client.invoke<LoadWalletResponse>(
          ctx, 'Wallet', 'LoadWallet', request, LoadWalletResponse());

  /// UnloadWallet unloads a currently loaded wallet with the specified name.
  /// deprecated: It will be removed in a future version.
  $async.Future<UnloadWalletResponse> unloadWallet(
          $pb.ClientContext? ctx, UnloadWalletRequest request) =>
      _client.invoke<UnloadWalletResponse>(
          ctx, 'Wallet', 'UnloadWallet', request, UnloadWalletResponse());

  /// ListWallets returns a list of all available wallets.
  $async.Future<ListWalletsResponse> listWallets(
          $pb.ClientContext? ctx, ListWalletsRequest request) =>
      _client.invoke<ListWalletsResponse>(
          ctx, 'Wallet', 'ListWallets', request, ListWalletsResponse());

  /// GetWalletInfo returns detailed information about a specific wallet.
  $async.Future<GetWalletInfoResponse> getWalletInfo(
          $pb.ClientContext? ctx, GetWalletInfoRequest request) =>
      _client.invoke<GetWalletInfoResponse>(
          ctx, 'Wallet', 'GetWalletInfo', request, GetWalletInfoResponse());

  /// UpdatePassword updates the password of an existing wallet.
  $async.Future<UpdatePasswordResponse> updatePassword(
          $pb.ClientContext? ctx, UpdatePasswordRequest request) =>
      _client.invoke<UpdatePasswordResponse>(
          ctx, 'Wallet', 'UpdatePassword', request, UpdatePasswordResponse());

  /// GetTotalBalance returns the total available balance of the wallet.
  $async.Future<GetTotalBalanceResponse> getTotalBalance(
          $pb.ClientContext? ctx, GetTotalBalanceRequest request) =>
      _client.invoke<GetTotalBalanceResponse>(
          ctx, 'Wallet', 'GetTotalBalance', request, GetTotalBalanceResponse());

  /// GetTotalStake returns the total stake amount in the wallet.
  $async.Future<GetTotalStakeResponse> getTotalStake(
          $pb.ClientContext? ctx, GetTotalStakeRequest request) =>
      _client.invoke<GetTotalStakeResponse>(
          ctx, 'Wallet', 'GetTotalStake', request, GetTotalStakeResponse());

  /// GetValidatorAddress retrieves the validator address associated with a public key.
  /// Deprecated: Will move into utils.
  $async.Future<GetValidatorAddressResponse> getValidatorAddress(
          $pb.ClientContext? ctx, GetValidatorAddressRequest request) =>
      _client.invoke<GetValidatorAddressResponse>(ctx, 'Wallet',
          'GetValidatorAddress', request, GetValidatorAddressResponse());

  /// GetAddressInfo returns detailed information about a specific address.
  $async.Future<GetAddressInfoResponse> getAddressInfo(
          $pb.ClientContext? ctx, GetAddressInfoRequest request) =>
      _client.invoke<GetAddressInfoResponse>(
          ctx, 'Wallet', 'GetAddressInfo', request, GetAddressInfoResponse());

  /// SetAddressLabel sets or updates the label for a given address.
  $async.Future<SetAddressLabelResponse> setAddressLabel(
          $pb.ClientContext? ctx, SetAddressLabelRequest request) =>
      _client.invoke<SetAddressLabelResponse>(
          ctx, 'Wallet', 'SetAddressLabel', request, SetAddressLabelResponse());

  /// GetNewAddress generates a new address for the specified wallet.
  $async.Future<GetNewAddressResponse> getNewAddress(
          $pb.ClientContext? ctx, GetNewAddressRequest request) =>
      _client.invoke<GetNewAddressResponse>(
          ctx, 'Wallet', 'GetNewAddress', request, GetNewAddressResponse());

  /// ListAddresses returns all addresses in the specified wallet.
  $async.Future<ListAddressesResponse> listAddresses(
          $pb.ClientContext? ctx, ListAddressesRequest request) =>
      _client.invoke<ListAddressesResponse>(
          ctx, 'Wallet', 'ListAddresses', request, ListAddressesResponse());

  /// SignMessage signs an arbitrary message using a wallet's private key.
  $async.Future<SignMessageResponse> signMessage(
          $pb.ClientContext? ctx, SignMessageRequest request) =>
      _client.invoke<SignMessageResponse>(
          ctx, 'Wallet', 'SignMessage', request, SignMessageResponse());

  /// SignRawTransaction signs a raw transaction for a specified wallet.
  $async.Future<SignRawTransactionResponse> signRawTransaction(
          $pb.ClientContext? ctx, SignRawTransactionRequest request) =>
      _client.invoke<SignRawTransactionResponse>(ctx, 'Wallet',
          'SignRawTransaction', request, SignRawTransactionResponse());

  /// ListTransactions returns a list of transactions for a wallet,
  /// optionally filtered by a specific address, with pagination support.
  $async.Future<ListTransactionsResponse> listTransactions(
          $pb.ClientContext? ctx, ListTransactionsRequest request) =>
      _client.invoke<ListTransactionsResponse>(ctx, 'Wallet',
          'ListTransactions', request, ListTransactionsResponse());

  /// SetDefaultFee sets the default fee for the wallet.
  $async.Future<SetDefaultFeeResponse> setDefaultFee(
          $pb.ClientContext? ctx, SetDefaultFeeRequest request) =>
      _client.invoke<SetDefaultFeeResponse>(
          ctx, 'Wallet', 'SetDefaultFee', request, SetDefaultFeeResponse());

  /// GetMnemonic returns the mnemonic (seed phrase) for the wallet.
  $async.Future<GetMnemonicResponse> getMnemonic(
          $pb.ClientContext? ctx, GetMnemonicRequest request) =>
      _client.invoke<GetMnemonicResponse>(
          ctx, 'Wallet', 'GetMnemonic', request, GetMnemonicResponse());

  /// GetPrivateKey returns the private key for a given address.
  $async.Future<GetPrivateKeyResponse> getPrivateKey(
          $pb.ClientContext? ctx, GetPrivateKeyRequest request) =>
      _client.invoke<GetPrivateKeyResponse>(
          ctx, 'Wallet', 'GetPrivateKey', request, GetPrivateKeyResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
