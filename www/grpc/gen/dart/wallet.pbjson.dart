// This is a generated file - do not edit.
//
// Generated from wallet.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use addressTypeDescriptor instead')
const AddressType$json = {
  '1': 'AddressType',
  '2': [
    {'1': 'ADDRESS_TYPE_TREASURY', '2': 0},
    {'1': 'ADDRESS_TYPE_VALIDATOR', '2': 1},
    {'1': 'ADDRESS_TYPE_BLS', '2': 2},
    {'1': 'ADDRESS_TYPE_ED25519', '2': 3},
    {'1': 'ADDRESS_TYPE_SECP256K1', '2': 4},
  ],
};

/// Descriptor for `AddressType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List addressTypeDescriptor = $convert.base64Decode(
    'CgtBZGRyZXNzVHlwZRIZChVBRERSRVNTX1RZUEVfVFJFQVNVUlkQABIaChZBRERSRVNTX1RZUE'
    'VfVkFMSURBVE9SEAESFAoQQUREUkVTU19UWVBFX0JMUxACEhgKFEFERFJFU1NfVFlQRV9FRDI1'
    'NTE5EAMSGgoWQUREUkVTU19UWVBFX1NFQ1AyNTZLMRAE');

@$core.Deprecated('Use txDirectionDescriptor instead')
const TxDirection$json = {
  '1': 'TxDirection',
  '2': [
    {'1': 'TX_DIRECTION_ANY', '2': 0},
    {'1': 'TX_DIRECTION_INCOMING', '2': 1},
    {'1': 'TX_DIRECTION_OUTGOING', '2': 2},
  ],
};

/// Descriptor for `TxDirection`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List txDirectionDescriptor = $convert.base64Decode(
    'CgtUeERpcmVjdGlvbhIUChBUWF9ESVJFQ1RJT05fQU5ZEAASGQoVVFhfRElSRUNUSU9OX0lOQ0'
    '9NSU5HEAESGQoVVFhfRElSRUNUSU9OX09VVEdPSU5HEAI=');

@$core.Deprecated('Use transactionStatusDescriptor instead')
const TransactionStatus$json = {
  '1': 'TransactionStatus',
  '2': [
    {'1': 'TRANSACTION_STATUS_PENDING', '2': 0},
    {'1': 'TRANSACTION_STATUS_CONFIRMED', '2': 1},
    {'1': 'TRANSACTION_STATUS_FAILED', '2': -1},
  ],
};

/// Descriptor for `TransactionStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List transactionStatusDescriptor = $convert.base64Decode(
    'ChFUcmFuc2FjdGlvblN0YXR1cxIeChpUUkFOU0FDVElPTl9TVEFUVVNfUEVORElORxAAEiAKHF'
    'RSQU5TQUNUSU9OX1NUQVRVU19DT05GSVJNRUQQARImChlUUkFOU0FDVElPTl9TVEFUVVNfRkFJ'
    'TEVEEP///////////wE=');

@$core.Deprecated('Use addressInfoDescriptor instead')
const AddressInfo$json = {
  '1': 'AddressInfo',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
    {'1': 'public_key', '3': 2, '4': 1, '5': 9, '10': 'publicKey'},
    {'1': 'label', '3': 3, '4': 1, '5': 9, '10': 'label'},
    {'1': 'path', '3': 4, '4': 1, '5': 9, '10': 'path'},
    {
      '1': 'address_type',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pactus.AddressType',
      '10': 'addressType'
    },
    {'1': 'balance', '3': 6, '4': 1, '5': 3, '10': 'balance'},
    {'1': 'stake', '3': 7, '4': 1, '5': 3, '10': 'stake'},
  ],
};

/// Descriptor for `AddressInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addressInfoDescriptor = $convert.base64Decode(
    'CgtBZGRyZXNzSW5mbxIYCgdhZGRyZXNzGAEgASgJUgdhZGRyZXNzEh0KCnB1YmxpY19rZXkYAi'
    'ABKAlSCXB1YmxpY0tleRIUCgVsYWJlbBgDIAEoCVIFbGFiZWwSEgoEcGF0aBgEIAEoCVIEcGF0'
    'aBI2CgxhZGRyZXNzX3R5cGUYBSABKA4yEy5wYWN0dXMuQWRkcmVzc1R5cGVSC2FkZHJlc3NUeX'
    'BlEhgKB2JhbGFuY2UYBiABKANSB2JhbGFuY2USFAoFc3Rha2UYByABKANSBXN0YWtl');

@$core.Deprecated('Use getNewAddressRequestDescriptor instead')
const GetNewAddressRequest$json = {
  '1': 'GetNewAddressRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'address_type',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.pactus.AddressType',
      '10': 'addressType'
    },
    {'1': 'label', '3': 3, '4': 1, '5': 9, '10': 'label'},
    {'1': 'password', '3': 4, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `GetNewAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getNewAddressRequestDescriptor = $convert.base64Decode(
    'ChRHZXROZXdBZGRyZXNzUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'I2CgxhZGRyZXNzX3R5cGUYAiABKA4yEy5wYWN0dXMuQWRkcmVzc1R5cGVSC2FkZHJlc3NUeXBl'
    'EhQKBWxhYmVsGAMgASgJUgVsYWJlbBIaCghwYXNzd29yZBgEIAEoCVIIcGFzc3dvcmQ=');

@$core.Deprecated('Use getNewAddressResponseDescriptor instead')
const GetNewAddressResponse$json = {
  '1': 'GetNewAddressResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'addr',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pactus.AddressInfo',
      '10': 'addr'
    },
  ],
};

/// Descriptor for `GetNewAddressResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getNewAddressResponseDescriptor = $convert.base64Decode(
    'ChVHZXROZXdBZGRyZXNzUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USJwoEYWRkchgCIAEoCzITLnBhY3R1cy5BZGRyZXNzSW5mb1IEYWRkcg==');

@$core.Deprecated('Use restoreWalletRequestDescriptor instead')
const RestoreWalletRequest$json = {
  '1': 'RestoreWalletRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'mnemonic', '3': 2, '4': 1, '5': 9, '10': 'mnemonic'},
    {'1': 'password', '3': 3, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `RestoreWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreWalletRequestDescriptor = $convert.base64Decode(
    'ChRSZXN0b3JlV2FsbGV0UmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'IaCghtbmVtb25pYxgCIAEoCVIIbW5lbW9uaWMSGgoIcGFzc3dvcmQYAyABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use restoreWalletResponseDescriptor instead')
const RestoreWalletResponse$json = {
  '1': 'RestoreWalletResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `RestoreWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreWalletResponseDescriptor = $convert.base64Decode(
    'ChVSZXN0b3JlV2FsbGV0UmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'U=');

@$core.Deprecated('Use migrateWalletRequestDescriptor instead')
const MigrateWalletRequest$json = {
  '1': 'MigrateWalletRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `MigrateWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List migrateWalletRequestDescriptor = $convert.base64Decode(
    'ChRNaWdyYXRlV2FsbGV0UmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZQ'
    '==');

@$core.Deprecated('Use migrateWalletResponseDescriptor instead')
const MigrateWalletResponse$json = {
  '1': 'MigrateWalletResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `MigrateWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List migrateWalletResponseDescriptor = $convert.base64Decode(
    'ChVNaWdyYXRlV2FsbGV0UmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'U=');

@$core.Deprecated('Use createWalletRequestDescriptor instead')
const CreateWalletRequest$json = {
  '1': 'CreateWalletRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `CreateWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWalletRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVXYWxsZXRSZXF1ZXN0Eh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW1lEh'
    'oKCHBhc3N3b3JkGAIgASgJUghwYXNzd29yZA==');

@$core.Deprecated('Use createWalletResponseDescriptor instead')
const CreateWalletResponse$json = {
  '1': 'CreateWalletResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'mnemonic', '3': 2, '4': 1, '5': 9, '10': 'mnemonic'},
  ],
};

/// Descriptor for `CreateWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWalletResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVXYWxsZXRSZXNwb25zZRIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'IaCghtbmVtb25pYxgCIAEoCVIIbW5lbW9uaWM=');

@$core.Deprecated('Use loadWalletRequestDescriptor instead')
const LoadWalletRequest$json = {
  '1': 'LoadWalletRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `LoadWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loadWalletRequestDescriptor = $convert.base64Decode(
    'ChFMb2FkV2FsbGV0UmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZQ==');

@$core.Deprecated('Use loadWalletResponseDescriptor instead')
const LoadWalletResponse$json = {
  '1': 'LoadWalletResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `LoadWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loadWalletResponseDescriptor = $convert.base64Decode(
    'ChJMb2FkV2FsbGV0UmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbWU=');

@$core.Deprecated('Use unloadWalletRequestDescriptor instead')
const UnloadWalletRequest$json = {
  '1': 'UnloadWalletRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `UnloadWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unloadWalletRequestDescriptor = $convert.base64Decode(
    'ChNVbmxvYWRXYWxsZXRSZXF1ZXN0Eh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW1l');

@$core.Deprecated('Use unloadWalletResponseDescriptor instead')
const UnloadWalletResponse$json = {
  '1': 'UnloadWalletResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `UnloadWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unloadWalletResponseDescriptor = $convert.base64Decode(
    'ChRVbmxvYWRXYWxsZXRSZXNwb25zZRIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZQ'
    '==');

@$core.Deprecated('Use getValidatorAddressRequestDescriptor instead')
const GetValidatorAddressRequest$json = {
  '1': 'GetValidatorAddressRequest',
  '2': [
    {'1': 'public_key', '3': 1, '4': 1, '5': 9, '10': 'publicKey'},
  ],
};

/// Descriptor for `GetValidatorAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getValidatorAddressRequestDescriptor =
    $convert.base64Decode(
        'ChpHZXRWYWxpZGF0b3JBZGRyZXNzUmVxdWVzdBIdCgpwdWJsaWNfa2V5GAEgASgJUglwdWJsaW'
        'NLZXk=');

@$core.Deprecated('Use getValidatorAddressResponseDescriptor instead')
const GetValidatorAddressResponse$json = {
  '1': 'GetValidatorAddressResponse',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `GetValidatorAddressResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getValidatorAddressResponseDescriptor =
    $convert.base64Decode(
        'ChtHZXRWYWxpZGF0b3JBZGRyZXNzUmVzcG9uc2USGAoHYWRkcmVzcxgBIAEoCVIHYWRkcmVzcw'
        '==');

@$core.Deprecated('Use signRawTransactionRequestDescriptor instead')
const SignRawTransactionRequest$json = {
  '1': 'SignRawTransactionRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'raw_transaction', '3': 2, '4': 1, '5': 9, '10': 'rawTransaction'},
    {'1': 'password', '3': 3, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `SignRawTransactionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signRawTransactionRequestDescriptor = $convert.base64Decode(
    'ChlTaWduUmF3VHJhbnNhY3Rpb25SZXF1ZXN0Eh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZX'
    'ROYW1lEicKD3Jhd190cmFuc2FjdGlvbhgCIAEoCVIOcmF3VHJhbnNhY3Rpb24SGgoIcGFzc3dv'
    'cmQYAyABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use signRawTransactionResponseDescriptor instead')
const SignRawTransactionResponse$json = {
  '1': 'SignRawTransactionResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {
      '1': 'signed_raw_transaction',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'signedRawTransaction'
    },
  ],
};

/// Descriptor for `SignRawTransactionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signRawTransactionResponseDescriptor =
    $convert.base64Decode(
        'ChpTaWduUmF3VHJhbnNhY3Rpb25SZXNwb25zZRIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdH'
        'JhbnNhY3Rpb25JZBI0ChZzaWduZWRfcmF3X3RyYW5zYWN0aW9uGAIgASgJUhRzaWduZWRSYXdU'
        'cmFuc2FjdGlvbg==');

@$core.Deprecated('Use getTotalBalanceRequestDescriptor instead')
const GetTotalBalanceRequest$json = {
  '1': 'GetTotalBalanceRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `GetTotalBalanceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTotalBalanceRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRUb3RhbEJhbGFuY2VSZXF1ZXN0Eh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW'
        '1l');

@$core.Deprecated('Use getTotalBalanceResponseDescriptor instead')
const GetTotalBalanceResponse$json = {
  '1': 'GetTotalBalanceResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'total_balance', '3': 2, '4': 1, '5': 3, '10': 'totalBalance'},
  ],
};

/// Descriptor for `GetTotalBalanceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTotalBalanceResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRUb3RhbEJhbGFuY2VSZXNwb25zZRIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0Tm'
        'FtZRIjCg10b3RhbF9iYWxhbmNlGAIgASgDUgx0b3RhbEJhbGFuY2U=');

@$core.Deprecated('Use signMessageRequestDescriptor instead')
const SignMessageRequest$json = {
  '1': 'SignMessageRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'address', '3': 3, '4': 1, '5': 9, '10': 'address'},
    {'1': 'message', '3': 4, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `SignMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signMessageRequestDescriptor = $convert.base64Decode(
    'ChJTaWduTWVzc2FnZVJlcXVlc3QSHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbWUSGg'
    'oIcGFzc3dvcmQYAiABKAlSCHBhc3N3b3JkEhgKB2FkZHJlc3MYAyABKAlSB2FkZHJlc3MSGAoH'
    'bWVzc2FnZRgEIAEoCVIHbWVzc2FnZQ==');

@$core.Deprecated('Use signMessageResponseDescriptor instead')
const SignMessageResponse$json = {
  '1': 'SignMessageResponse',
  '2': [
    {'1': 'signature', '3': 1, '4': 1, '5': 9, '10': 'signature'},
  ],
};

/// Descriptor for `SignMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signMessageResponseDescriptor =
    $convert.base64Decode(
        'ChNTaWduTWVzc2FnZVJlc3BvbnNlEhwKCXNpZ25hdHVyZRgBIAEoCVIJc2lnbmF0dXJl');

@$core.Deprecated('Use getTotalStakeRequestDescriptor instead')
const GetTotalStakeRequest$json = {
  '1': 'GetTotalStakeRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `GetTotalStakeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTotalStakeRequestDescriptor = $convert.base64Decode(
    'ChRHZXRUb3RhbFN0YWtlUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZQ'
    '==');

@$core.Deprecated('Use getTotalStakeResponseDescriptor instead')
const GetTotalStakeResponse$json = {
  '1': 'GetTotalStakeResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'total_stake', '3': 2, '4': 1, '5': 3, '10': 'totalStake'},
  ],
};

/// Descriptor for `GetTotalStakeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTotalStakeResponseDescriptor = $convert.base64Decode(
    'ChVHZXRUb3RhbFN0YWtlUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USHwoLdG90YWxfc3Rha2UYAiABKANSCnRvdGFsU3Rha2U=');

@$core.Deprecated('Use getAddressInfoRequestDescriptor instead')
const GetAddressInfoRequest$json = {
  '1': 'GetAddressInfoRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `GetAddressInfoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAddressInfoRequestDescriptor = $convert.base64Decode(
    'ChVHZXRBZGRyZXNzSW5mb1JlcXVlc3QSHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USGAoHYWRkcmVzcxgCIAEoCVIHYWRkcmVzcw==');

@$core.Deprecated('Use getAddressInfoResponseDescriptor instead')
const GetAddressInfoResponse$json = {
  '1': 'GetAddressInfoResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'addr',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pactus.AddressInfo',
      '10': 'addr'
    },
  ],
};

/// Descriptor for `GetAddressInfoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAddressInfoResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRBZGRyZXNzSW5mb1Jlc3BvbnNlEh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW'
        '1lEicKBGFkZHIYAiABKAsyEy5wYWN0dXMuQWRkcmVzc0luZm9SBGFkZHI=');

@$core.Deprecated('Use setAddressLabelRequestDescriptor instead')
const SetAddressLabelRequest$json = {
  '1': 'SetAddressLabelRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'address', '3': 3, '4': 1, '5': 9, '10': 'address'},
    {'1': 'label', '3': 4, '4': 1, '5': 9, '10': 'label'},
  ],
};

/// Descriptor for `SetAddressLabelRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setAddressLabelRequestDescriptor = $convert.base64Decode(
    'ChZTZXRBZGRyZXNzTGFiZWxSZXF1ZXN0Eh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW'
    '1lEhoKCHBhc3N3b3JkGAIgASgJUghwYXNzd29yZBIYCgdhZGRyZXNzGAMgASgJUgdhZGRyZXNz'
    'EhQKBWxhYmVsGAQgASgJUgVsYWJlbA==');

@$core.Deprecated('Use setAddressLabelResponseDescriptor instead')
const SetAddressLabelResponse$json = {
  '1': 'SetAddressLabelResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
    {'1': 'label', '3': 3, '4': 1, '5': 9, '10': 'label'},
  ],
};

/// Descriptor for `SetAddressLabelResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setAddressLabelResponseDescriptor = $convert.base64Decode(
    'ChdTZXRBZGRyZXNzTGFiZWxSZXNwb25zZRIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0Tm'
    'FtZRIYCgdhZGRyZXNzGAIgASgJUgdhZGRyZXNzEhQKBWxhYmVsGAMgASgJUgVsYWJlbA==');

@$core.Deprecated('Use listWalletsRequestDescriptor instead')
const ListWalletsRequest$json = {
  '1': 'ListWalletsRequest',
};

/// Descriptor for `ListWalletsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWalletsRequestDescriptor =
    $convert.base64Decode('ChJMaXN0V2FsbGV0c1JlcXVlc3Q=');

@$core.Deprecated('Use listWalletsResponseDescriptor instead')
const ListWalletsResponse$json = {
  '1': 'ListWalletsResponse',
  '2': [
    {'1': 'wallets', '3': 1, '4': 3, '5': 9, '10': 'wallets'},
  ],
};

/// Descriptor for `ListWalletsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWalletsResponseDescriptor =
    $convert.base64Decode(
        'ChNMaXN0V2FsbGV0c1Jlc3BvbnNlEhgKB3dhbGxldHMYASADKAlSB3dhbGxldHM=');

@$core.Deprecated('Use getWalletInfoRequestDescriptor instead')
const GetWalletInfoRequest$json = {
  '1': 'GetWalletInfoRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `GetWalletInfoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletInfoRequestDescriptor = $convert.base64Decode(
    'ChRHZXRXYWxsZXRJbmZvUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZQ'
    '==');

@$core.Deprecated('Use getWalletInfoResponseDescriptor instead')
const GetWalletInfoResponse$json = {
  '1': 'GetWalletInfoResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'version', '3': 2, '4': 1, '5': 5, '10': 'version'},
    {'1': 'network', '3': 3, '4': 1, '5': 9, '10': 'network'},
    {'1': 'encrypted', '3': 4, '4': 1, '5': 8, '10': 'encrypted'},
    {'1': 'uuid', '3': 5, '4': 1, '5': 9, '10': 'uuid'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 3, '10': 'createdAt'},
    {'1': 'default_fee', '3': 7, '4': 1, '5': 3, '10': 'defaultFee'},
    {'1': 'driver', '3': 8, '4': 1, '5': 9, '10': 'driver'},
    {'1': 'path', '3': 9, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `GetWalletInfoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletInfoResponseDescriptor = $convert.base64Decode(
    'ChVHZXRXYWxsZXRJbmZvUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USGAoHdmVyc2lvbhgCIAEoBVIHdmVyc2lvbhIYCgduZXR3b3JrGAMgASgJUgduZXR3b3JrEhwK'
    'CWVuY3J5cHRlZBgEIAEoCFIJZW5jcnlwdGVkEhIKBHV1aWQYBSABKAlSBHV1aWQSHQoKY3JlYX'
    'RlZF9hdBgGIAEoA1IJY3JlYXRlZEF0Eh8KC2RlZmF1bHRfZmVlGAcgASgDUgpkZWZhdWx0RmVl'
    'EhYKBmRyaXZlchgIIAEoCVIGZHJpdmVyEhIKBHBhdGgYCSABKAlSBHBhdGg=');

@$core.Deprecated('Use listAddressesRequestDescriptor instead')
const ListAddressesRequest$json = {
  '1': 'ListAddressesRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'address_types',
      '3': 2,
      '4': 3,
      '5': 14,
      '6': '.pactus.AddressType',
      '10': 'addressTypes'
    },
    {'1': 'include_balance', '3': 3, '4': 1, '5': 8, '10': 'includeBalance'},
    {'1': 'include_stake', '3': 4, '4': 1, '5': 8, '10': 'includeStake'},
  ],
};

/// Descriptor for `ListAddressesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAddressesRequestDescriptor = $convert.base64Decode(
    'ChRMaXN0QWRkcmVzc2VzUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'I4Cg1hZGRyZXNzX3R5cGVzGAIgAygOMhMucGFjdHVzLkFkZHJlc3NUeXBlUgxhZGRyZXNzVHlw'
    'ZXMSJwoPaW5jbHVkZV9iYWxhbmNlGAMgASgIUg5pbmNsdWRlQmFsYW5jZRIjCg1pbmNsdWRlX3'
    'N0YWtlGAQgASgIUgxpbmNsdWRlU3Rha2U=');

@$core.Deprecated('Use listAddressesResponseDescriptor instead')
const ListAddressesResponse$json = {
  '1': 'ListAddressesResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'addrs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pactus.AddressInfo',
      '10': 'addrs'
    },
  ],
};

/// Descriptor for `ListAddressesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAddressesResponseDescriptor = $convert.base64Decode(
    'ChVMaXN0QWRkcmVzc2VzUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USKQoFYWRkcnMYAiADKAsyEy5wYWN0dXMuQWRkcmVzc0luZm9SBWFkZHJz');

@$core.Deprecated('Use updatePasswordRequestDescriptor instead')
const UpdatePasswordRequest$json = {
  '1': 'UpdatePasswordRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'old_password', '3': 2, '4': 1, '5': 9, '10': 'oldPassword'},
    {'1': 'new_password', '3': 3, '4': 1, '5': 9, '10': 'newPassword'},
  ],
};

/// Descriptor for `UpdatePasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePasswordRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVQYXNzd29yZFJlcXVlc3QSHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'USIQoMb2xkX3Bhc3N3b3JkGAIgASgJUgtvbGRQYXNzd29yZBIhCgxuZXdfcGFzc3dvcmQYAyAB'
    'KAlSC25ld1Bhc3N3b3Jk');

@$core.Deprecated('Use updatePasswordResponseDescriptor instead')
const UpdatePasswordResponse$json = {
  '1': 'UpdatePasswordResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `UpdatePasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePasswordResponseDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVQYXNzd29yZFJlc3BvbnNlEh8KC3dhbGxldF9uYW1lGAEgASgJUgp3YWxsZXROYW'
        '1l');

@$core.Deprecated('Use walletTransactionInfoDescriptor instead')
const WalletTransactionInfo$json = {
  '1': 'WalletTransactionInfo',
  '2': [
    {'1': 'no', '3': 1, '4': 1, '5': 3, '10': 'no'},
    {'1': 'tx_id', '3': 2, '4': 1, '5': 9, '10': 'txId'},
    {'1': 'sender', '3': 3, '4': 1, '5': 9, '10': 'sender'},
    {'1': 'receiver', '3': 4, '4': 1, '5': 9, '10': 'receiver'},
    {
      '1': 'direction',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pactus.TxDirection',
      '10': 'direction'
    },
    {'1': 'amount', '3': 6, '4': 1, '5': 3, '10': 'amount'},
    {'1': 'fee', '3': 7, '4': 1, '5': 3, '10': 'fee'},
    {'1': 'memo', '3': 8, '4': 1, '5': 9, '10': 'memo'},
    {
      '1': 'status',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pactus.TransactionStatus',
      '10': 'status'
    },
    {'1': 'block_height', '3': 10, '4': 1, '5': 13, '10': 'blockHeight'},
    {
      '1': 'payload_type',
      '3': 11,
      '4': 1,
      '5': 14,
      '6': '.pactus.PayloadType',
      '10': 'payloadType'
    },
    {'1': 'data', '3': 12, '4': 1, '5': 12, '10': 'data'},
    {'1': 'comment', '3': 13, '4': 1, '5': 9, '10': 'comment'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 3, '10': 'createdAt'},
    {'1': 'updated_at', '3': 15, '4': 1, '5': 3, '10': 'updatedAt'},
    {'1': 'block_time', '3': 16, '4': 1, '5': 13, '10': 'blockTime'},
  ],
};

/// Descriptor for `WalletTransactionInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List walletTransactionInfoDescriptor = $convert.base64Decode(
    'ChVXYWxsZXRUcmFuc2FjdGlvbkluZm8SDgoCbm8YASABKANSAm5vEhMKBXR4X2lkGAIgASgJUg'
    'R0eElkEhYKBnNlbmRlchgDIAEoCVIGc2VuZGVyEhoKCHJlY2VpdmVyGAQgASgJUghyZWNlaXZl'
    'chIxCglkaXJlY3Rpb24YBSABKA4yEy5wYWN0dXMuVHhEaXJlY3Rpb25SCWRpcmVjdGlvbhIWCg'
    'ZhbW91bnQYBiABKANSBmFtb3VudBIQCgNmZWUYByABKANSA2ZlZRISCgRtZW1vGAggASgJUgRt'
    'ZW1vEjEKBnN0YXR1cxgJIAEoDjIZLnBhY3R1cy5UcmFuc2FjdGlvblN0YXR1c1IGc3RhdHVzEi'
    'EKDGJsb2NrX2hlaWdodBgKIAEoDVILYmxvY2tIZWlnaHQSNgoMcGF5bG9hZF90eXBlGAsgASgO'
    'MhMucGFjdHVzLlBheWxvYWRUeXBlUgtwYXlsb2FkVHlwZRISCgRkYXRhGAwgASgMUgRkYXRhEh'
    'gKB2NvbW1lbnQYDSABKAlSB2NvbW1lbnQSHQoKY3JlYXRlZF9hdBgOIAEoA1IJY3JlYXRlZEF0'
    'Eh0KCnVwZGF0ZWRfYXQYDyABKANSCXVwZGF0ZWRBdBIdCgpibG9ja190aW1lGBAgASgNUglibG'
    '9ja1RpbWU=');

@$core.Deprecated('Use listTransactionsRequestDescriptor instead')
const ListTransactionsRequest$json = {
  '1': 'ListTransactionsRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
    {
      '1': 'direction',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.pactus.TxDirection',
      '10': 'direction'
    },
    {'1': 'count', '3': 4, '4': 1, '5': 5, '10': 'count'},
    {'1': 'skip', '3': 5, '4': 1, '5': 5, '10': 'skip'},
  ],
};

/// Descriptor for `ListTransactionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransactionsRequestDescriptor = $convert.base64Decode(
    'ChdMaXN0VHJhbnNhY3Rpb25zUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0Tm'
    'FtZRIYCgdhZGRyZXNzGAIgASgJUgdhZGRyZXNzEjEKCWRpcmVjdGlvbhgDIAEoDjITLnBhY3R1'
    'cy5UeERpcmVjdGlvblIJZGlyZWN0aW9uEhQKBWNvdW50GAQgASgFUgVjb3VudBISCgRza2lwGA'
    'UgASgFUgRza2lw');

@$core.Deprecated('Use listTransactionsResponseDescriptor instead')
const ListTransactionsResponse$json = {
  '1': 'ListTransactionsResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {
      '1': 'txs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pactus.WalletTransactionInfo',
      '10': 'txs'
    },
  ],
};

/// Descriptor for `ListTransactionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTransactionsResponseDescriptor =
    $convert.base64Decode(
        'ChhMaXN0VHJhbnNhY3Rpb25zUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE'
        '5hbWUSLwoDdHhzGAIgAygLMh0ucGFjdHVzLldhbGxldFRyYW5zYWN0aW9uSW5mb1IDdHhz');

@$core.Deprecated('Use setDefaultFeeRequestDescriptor instead')
const SetDefaultFeeRequest$json = {
  '1': 'SetDefaultFeeRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'amount', '3': 2, '4': 1, '5': 3, '10': 'amount'},
  ],
};

/// Descriptor for `SetDefaultFeeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDefaultFeeRequestDescriptor = $convert.base64Decode(
    'ChRTZXREZWZhdWx0RmVlUmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'IWCgZhbW91bnQYAiABKANSBmFtb3VudA==');

@$core.Deprecated('Use setDefaultFeeResponseDescriptor instead')
const SetDefaultFeeResponse$json = {
  '1': 'SetDefaultFeeResponse',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
  ],
};

/// Descriptor for `SetDefaultFeeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDefaultFeeResponseDescriptor = $convert.base64Decode(
    'ChVTZXREZWZhdWx0RmVlUmVzcG9uc2USHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbW'
    'U=');

@$core.Deprecated('Use getMnemonicRequestDescriptor instead')
const GetMnemonicRequest$json = {
  '1': 'GetMnemonicRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `GetMnemonicRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMnemonicRequestDescriptor = $convert.base64Decode(
    'ChJHZXRNbmVtb25pY1JlcXVlc3QSHwoLd2FsbGV0X25hbWUYASABKAlSCndhbGxldE5hbWUSGg'
    'oIcGFzc3dvcmQYAiABKAlSCHBhc3N3b3Jk');

@$core.Deprecated('Use getMnemonicResponseDescriptor instead')
const GetMnemonicResponse$json = {
  '1': 'GetMnemonicResponse',
  '2': [
    {'1': 'mnemonic', '3': 1, '4': 1, '5': 9, '10': 'mnemonic'},
  ],
};

/// Descriptor for `GetMnemonicResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMnemonicResponseDescriptor =
    $convert.base64Decode(
        'ChNHZXRNbmVtb25pY1Jlc3BvbnNlEhoKCG1uZW1vbmljGAEgASgJUghtbmVtb25pYw==');

@$core.Deprecated('Use getPrivateKeyRequestDescriptor instead')
const GetPrivateKeyRequest$json = {
  '1': 'GetPrivateKeyRequest',
  '2': [
    {'1': 'wallet_name', '3': 1, '4': 1, '5': 9, '10': 'walletName'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'address', '3': 3, '4': 1, '5': 9, '10': 'address'},
  ],
};

/// Descriptor for `GetPrivateKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPrivateKeyRequestDescriptor = $convert.base64Decode(
    'ChRHZXRQcml2YXRlS2V5UmVxdWVzdBIfCgt3YWxsZXRfbmFtZRgBIAEoCVIKd2FsbGV0TmFtZR'
    'IaCghwYXNzd29yZBgCIAEoCVIIcGFzc3dvcmQSGAoHYWRkcmVzcxgDIAEoCVIHYWRkcmVzcw==');

@$core.Deprecated('Use getPrivateKeyResponseDescriptor instead')
const GetPrivateKeyResponse$json = {
  '1': 'GetPrivateKeyResponse',
  '2': [
    {'1': 'private_key', '3': 1, '4': 1, '5': 9, '10': 'privateKey'},
  ],
};

/// Descriptor for `GetPrivateKeyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPrivateKeyResponseDescriptor = $convert.base64Decode(
    'ChVHZXRQcml2YXRlS2V5UmVzcG9uc2USHwoLcHJpdmF0ZV9rZXkYASABKAlSCnByaXZhdGVLZX'
    'k=');

const $core.Map<$core.String, $core.dynamic> WalletServiceBase$json = {
  '1': 'Wallet',
  '2': [
    {
      '1': 'CreateWallet',
      '2': '.pactus.CreateWalletRequest',
      '3': '.pactus.CreateWalletResponse'
    },
    {
      '1': 'RestoreWallet',
      '2': '.pactus.RestoreWalletRequest',
      '3': '.pactus.RestoreWalletResponse'
    },
    {
      '1': 'MigrateWallet',
      '2': '.pactus.MigrateWalletRequest',
      '3': '.pactus.MigrateWalletResponse'
    },
    {
      '1': 'LoadWallet',
      '2': '.pactus.LoadWalletRequest',
      '3': '.pactus.LoadWalletResponse'
    },
    {
      '1': 'UnloadWallet',
      '2': '.pactus.UnloadWalletRequest',
      '3': '.pactus.UnloadWalletResponse'
    },
    {
      '1': 'ListWallets',
      '2': '.pactus.ListWalletsRequest',
      '3': '.pactus.ListWalletsResponse'
    },
    {
      '1': 'GetWalletInfo',
      '2': '.pactus.GetWalletInfoRequest',
      '3': '.pactus.GetWalletInfoResponse'
    },
    {
      '1': 'UpdatePassword',
      '2': '.pactus.UpdatePasswordRequest',
      '3': '.pactus.UpdatePasswordResponse'
    },
    {
      '1': 'GetTotalBalance',
      '2': '.pactus.GetTotalBalanceRequest',
      '3': '.pactus.GetTotalBalanceResponse'
    },
    {
      '1': 'GetTotalStake',
      '2': '.pactus.GetTotalStakeRequest',
      '3': '.pactus.GetTotalStakeResponse'
    },
    {
      '1': 'GetValidatorAddress',
      '2': '.pactus.GetValidatorAddressRequest',
      '3': '.pactus.GetValidatorAddressResponse'
    },
    {
      '1': 'GetAddressInfo',
      '2': '.pactus.GetAddressInfoRequest',
      '3': '.pactus.GetAddressInfoResponse'
    },
    {
      '1': 'SetAddressLabel',
      '2': '.pactus.SetAddressLabelRequest',
      '3': '.pactus.SetAddressLabelResponse'
    },
    {
      '1': 'GetNewAddress',
      '2': '.pactus.GetNewAddressRequest',
      '3': '.pactus.GetNewAddressResponse'
    },
    {
      '1': 'ListAddresses',
      '2': '.pactus.ListAddressesRequest',
      '3': '.pactus.ListAddressesResponse'
    },
    {
      '1': 'SignMessage',
      '2': '.pactus.SignMessageRequest',
      '3': '.pactus.SignMessageResponse'
    },
    {
      '1': 'SignRawTransaction',
      '2': '.pactus.SignRawTransactionRequest',
      '3': '.pactus.SignRawTransactionResponse'
    },
    {
      '1': 'ListTransactions',
      '2': '.pactus.ListTransactionsRequest',
      '3': '.pactus.ListTransactionsResponse'
    },
    {
      '1': 'SetDefaultFee',
      '2': '.pactus.SetDefaultFeeRequest',
      '3': '.pactus.SetDefaultFeeResponse'
    },
    {
      '1': 'GetMnemonic',
      '2': '.pactus.GetMnemonicRequest',
      '3': '.pactus.GetMnemonicResponse'
    },
    {
      '1': 'GetPrivateKey',
      '2': '.pactus.GetPrivateKeyRequest',
      '3': '.pactus.GetPrivateKeyResponse'
    },
  ],
};

@$core.Deprecated('Use walletServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    WalletServiceBase$messageJson = {
  '.pactus.CreateWalletRequest': CreateWalletRequest$json,
  '.pactus.CreateWalletResponse': CreateWalletResponse$json,
  '.pactus.RestoreWalletRequest': RestoreWalletRequest$json,
  '.pactus.RestoreWalletResponse': RestoreWalletResponse$json,
  '.pactus.MigrateWalletRequest': MigrateWalletRequest$json,
  '.pactus.MigrateWalletResponse': MigrateWalletResponse$json,
  '.pactus.LoadWalletRequest': LoadWalletRequest$json,
  '.pactus.LoadWalletResponse': LoadWalletResponse$json,
  '.pactus.UnloadWalletRequest': UnloadWalletRequest$json,
  '.pactus.UnloadWalletResponse': UnloadWalletResponse$json,
  '.pactus.ListWalletsRequest': ListWalletsRequest$json,
  '.pactus.ListWalletsResponse': ListWalletsResponse$json,
  '.pactus.GetWalletInfoRequest': GetWalletInfoRequest$json,
  '.pactus.GetWalletInfoResponse': GetWalletInfoResponse$json,
  '.pactus.UpdatePasswordRequest': UpdatePasswordRequest$json,
  '.pactus.UpdatePasswordResponse': UpdatePasswordResponse$json,
  '.pactus.GetTotalBalanceRequest': GetTotalBalanceRequest$json,
  '.pactus.GetTotalBalanceResponse': GetTotalBalanceResponse$json,
  '.pactus.GetTotalStakeRequest': GetTotalStakeRequest$json,
  '.pactus.GetTotalStakeResponse': GetTotalStakeResponse$json,
  '.pactus.GetValidatorAddressRequest': GetValidatorAddressRequest$json,
  '.pactus.GetValidatorAddressResponse': GetValidatorAddressResponse$json,
  '.pactus.GetAddressInfoRequest': GetAddressInfoRequest$json,
  '.pactus.GetAddressInfoResponse': GetAddressInfoResponse$json,
  '.pactus.AddressInfo': AddressInfo$json,
  '.pactus.SetAddressLabelRequest': SetAddressLabelRequest$json,
  '.pactus.SetAddressLabelResponse': SetAddressLabelResponse$json,
  '.pactus.GetNewAddressRequest': GetNewAddressRequest$json,
  '.pactus.GetNewAddressResponse': GetNewAddressResponse$json,
  '.pactus.ListAddressesRequest': ListAddressesRequest$json,
  '.pactus.ListAddressesResponse': ListAddressesResponse$json,
  '.pactus.SignMessageRequest': SignMessageRequest$json,
  '.pactus.SignMessageResponse': SignMessageResponse$json,
  '.pactus.SignRawTransactionRequest': SignRawTransactionRequest$json,
  '.pactus.SignRawTransactionResponse': SignRawTransactionResponse$json,
  '.pactus.ListTransactionsRequest': ListTransactionsRequest$json,
  '.pactus.ListTransactionsResponse': ListTransactionsResponse$json,
  '.pactus.WalletTransactionInfo': WalletTransactionInfo$json,
  '.pactus.SetDefaultFeeRequest': SetDefaultFeeRequest$json,
  '.pactus.SetDefaultFeeResponse': SetDefaultFeeResponse$json,
  '.pactus.GetMnemonicRequest': GetMnemonicRequest$json,
  '.pactus.GetMnemonicResponse': GetMnemonicResponse$json,
  '.pactus.GetPrivateKeyRequest': GetPrivateKeyRequest$json,
  '.pactus.GetPrivateKeyResponse': GetPrivateKeyResponse$json,
};

/// Descriptor for `Wallet`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List walletServiceDescriptor = $convert.base64Decode(
    'CgZXYWxsZXQSSQoMQ3JlYXRlV2FsbGV0EhsucGFjdHVzLkNyZWF0ZVdhbGxldFJlcXVlc3QaHC'
    '5wYWN0dXMuQ3JlYXRlV2FsbGV0UmVzcG9uc2USTAoNUmVzdG9yZVdhbGxldBIcLnBhY3R1cy5S'
    'ZXN0b3JlV2FsbGV0UmVxdWVzdBodLnBhY3R1cy5SZXN0b3JlV2FsbGV0UmVzcG9uc2USTAoNTW'
    'lncmF0ZVdhbGxldBIcLnBhY3R1cy5NaWdyYXRlV2FsbGV0UmVxdWVzdBodLnBhY3R1cy5NaWdy'
    'YXRlV2FsbGV0UmVzcG9uc2USQwoKTG9hZFdhbGxldBIZLnBhY3R1cy5Mb2FkV2FsbGV0UmVxdW'
    'VzdBoaLnBhY3R1cy5Mb2FkV2FsbGV0UmVzcG9uc2USSQoMVW5sb2FkV2FsbGV0EhsucGFjdHVz'
    'LlVubG9hZFdhbGxldFJlcXVlc3QaHC5wYWN0dXMuVW5sb2FkV2FsbGV0UmVzcG9uc2USRgoLTG'
    'lzdFdhbGxldHMSGi5wYWN0dXMuTGlzdFdhbGxldHNSZXF1ZXN0GhsucGFjdHVzLkxpc3RXYWxs'
    'ZXRzUmVzcG9uc2USTAoNR2V0V2FsbGV0SW5mbxIcLnBhY3R1cy5HZXRXYWxsZXRJbmZvUmVxdW'
    'VzdBodLnBhY3R1cy5HZXRXYWxsZXRJbmZvUmVzcG9uc2USTwoOVXBkYXRlUGFzc3dvcmQSHS5w'
    'YWN0dXMuVXBkYXRlUGFzc3dvcmRSZXF1ZXN0Gh4ucGFjdHVzLlVwZGF0ZVBhc3N3b3JkUmVzcG'
    '9uc2USUgoPR2V0VG90YWxCYWxhbmNlEh4ucGFjdHVzLkdldFRvdGFsQmFsYW5jZVJlcXVlc3Qa'
    'Hy5wYWN0dXMuR2V0VG90YWxCYWxhbmNlUmVzcG9uc2USTAoNR2V0VG90YWxTdGFrZRIcLnBhY3'
    'R1cy5HZXRUb3RhbFN0YWtlUmVxdWVzdBodLnBhY3R1cy5HZXRUb3RhbFN0YWtlUmVzcG9uc2US'
    'XgoTR2V0VmFsaWRhdG9yQWRkcmVzcxIiLnBhY3R1cy5HZXRWYWxpZGF0b3JBZGRyZXNzUmVxdW'
    'VzdBojLnBhY3R1cy5HZXRWYWxpZGF0b3JBZGRyZXNzUmVzcG9uc2USTwoOR2V0QWRkcmVzc0lu'
    'Zm8SHS5wYWN0dXMuR2V0QWRkcmVzc0luZm9SZXF1ZXN0Gh4ucGFjdHVzLkdldEFkZHJlc3NJbm'
    'ZvUmVzcG9uc2USUgoPU2V0QWRkcmVzc0xhYmVsEh4ucGFjdHVzLlNldEFkZHJlc3NMYWJlbFJl'
    'cXVlc3QaHy5wYWN0dXMuU2V0QWRkcmVzc0xhYmVsUmVzcG9uc2USTAoNR2V0TmV3QWRkcmVzcx'
    'IcLnBhY3R1cy5HZXROZXdBZGRyZXNzUmVxdWVzdBodLnBhY3R1cy5HZXROZXdBZGRyZXNzUmVz'
    'cG9uc2USTAoNTGlzdEFkZHJlc3NlcxIcLnBhY3R1cy5MaXN0QWRkcmVzc2VzUmVxdWVzdBodLn'
    'BhY3R1cy5MaXN0QWRkcmVzc2VzUmVzcG9uc2USRgoLU2lnbk1lc3NhZ2USGi5wYWN0dXMuU2ln'
    'bk1lc3NhZ2VSZXF1ZXN0GhsucGFjdHVzLlNpZ25NZXNzYWdlUmVzcG9uc2USWwoSU2lnblJhd1'
    'RyYW5zYWN0aW9uEiEucGFjdHVzLlNpZ25SYXdUcmFuc2FjdGlvblJlcXVlc3QaIi5wYWN0dXMu'
    'U2lnblJhd1RyYW5zYWN0aW9uUmVzcG9uc2USVQoQTGlzdFRyYW5zYWN0aW9ucxIfLnBhY3R1cy'
    '5MaXN0VHJhbnNhY3Rpb25zUmVxdWVzdBogLnBhY3R1cy5MaXN0VHJhbnNhY3Rpb25zUmVzcG9u'
    'c2USTAoNU2V0RGVmYXVsdEZlZRIcLnBhY3R1cy5TZXREZWZhdWx0RmVlUmVxdWVzdBodLnBhY3'
    'R1cy5TZXREZWZhdWx0RmVlUmVzcG9uc2USRgoLR2V0TW5lbW9uaWMSGi5wYWN0dXMuR2V0TW5l'
    'bW9uaWNSZXF1ZXN0GhsucGFjdHVzLkdldE1uZW1vbmljUmVzcG9uc2USTAoNR2V0UHJpdmF0ZU'
    'tleRIcLnBhY3R1cy5HZXRQcml2YXRlS2V5UmVxdWVzdBodLnBhY3R1cy5HZXRQcml2YXRlS2V5'
    'UmVzcG9uc2U=');
