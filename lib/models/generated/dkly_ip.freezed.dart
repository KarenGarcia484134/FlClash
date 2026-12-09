// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../dkly_ip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DklyIpInfo {

 String get ip; String? get ipType; String? get hostname; int? get asn; String? get organization; String? get connectionType; String? get connectionDomain; String? get route; String? get companyName; String? get companyDomain; String? get companyType; String? get carrierName; String? get carrierMcc; String? get carrierMnc; String? get continentCode; String? get continentName; String? get countryCode; String? get countryName; String? get countryEmoji; String? get regionCode; String? get regionName; String? get city; String? get postal; double? get latitude; double? get longitude; bool get inEu; String? get timeZoneId; String? get timeZoneAbbreviation; int? get timeZoneOffset; bool get inDaylightSaving; String? get currencyCode; String? get currencyName; String? get currencySymbol; bool get hasSecurityData; bool get isVpn; bool get isProxy; bool get isTor; bool get isTorExit; bool get isRelay; bool get isCloudProvider; bool get isAbuser; bool get isAttacker; bool get isThreat; bool get isAnonymous; bool get isBogon;
/// Create a copy of DklyIpInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DklyIpInfoCopyWith<DklyIpInfo> get copyWith => _$DklyIpInfoCopyWithImpl<DklyIpInfo>(this as DklyIpInfo, _$identity);

  /// Serializes this DklyIpInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DklyIpInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DklyIpInfo&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.ipType, _this.ipType) || other.ipType == _this.ipType)&&(identical(other.hostname, _this.hostname) || other.hostname == _this.hostname)&&(identical(other.asn, _this.asn) || other.asn == _this.asn)&&(identical(other.organization, _this.organization) || other.organization == _this.organization)&&(identical(other.connectionType, _this.connectionType) || other.connectionType == _this.connectionType)&&(identical(other.connectionDomain, _this.connectionDomain) || other.connectionDomain == _this.connectionDomain)&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.companyDomain, _this.companyDomain) || other.companyDomain == _this.companyDomain)&&(identical(other.companyType, _this.companyType) || other.companyType == _this.companyType)&&(identical(other.carrierName, _this.carrierName) || other.carrierName == _this.carrierName)&&(identical(other.carrierMcc, _this.carrierMcc) || other.carrierMcc == _this.carrierMcc)&&(identical(other.carrierMnc, _this.carrierMnc) || other.carrierMnc == _this.carrierMnc)&&(identical(other.continentCode, _this.continentCode) || other.continentCode == _this.continentCode)&&(identical(other.continentName, _this.continentName) || other.continentName == _this.continentName)&&(identical(other.countryCode, _this.countryCode) || other.countryCode == _this.countryCode)&&(identical(other.countryName, _this.countryName) || other.countryName == _this.countryName)&&(identical(other.countryEmoji, _this.countryEmoji) || other.countryEmoji == _this.countryEmoji)&&(identical(other.regionCode, _this.regionCode) || other.regionCode == _this.regionCode)&&(identical(other.regionName, _this.regionName) || other.regionName == _this.regionName)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.postal, _this.postal) || other.postal == _this.postal)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.inEu, _this.inEu) || other.inEu == _this.inEu)&&(identical(other.timeZoneId, _this.timeZoneId) || other.timeZoneId == _this.timeZoneId)&&(identical(other.timeZoneAbbreviation, _this.timeZoneAbbreviation) || other.timeZoneAbbreviation == _this.timeZoneAbbreviation)&&(identical(other.timeZoneOffset, _this.timeZoneOffset) || other.timeZoneOffset == _this.timeZoneOffset)&&(identical(other.inDaylightSaving, _this.inDaylightSaving) || other.inDaylightSaving == _this.inDaylightSaving)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.currencyName, _this.currencyName) || other.currencyName == _this.currencyName)&&(identical(other.currencySymbol, _this.currencySymbol) || other.currencySymbol == _this.currencySymbol)&&(identical(other.hasSecurityData, _this.hasSecurityData) || other.hasSecurityData == _this.hasSecurityData)&&(identical(other.isVpn, _this.isVpn) || other.isVpn == _this.isVpn)&&(identical(other.isProxy, _this.isProxy) || other.isProxy == _this.isProxy)&&(identical(other.isTor, _this.isTor) || other.isTor == _this.isTor)&&(identical(other.isTorExit, _this.isTorExit) || other.isTorExit == _this.isTorExit)&&(identical(other.isRelay, _this.isRelay) || other.isRelay == _this.isRelay)&&(identical(other.isCloudProvider, _this.isCloudProvider) || other.isCloudProvider == _this.isCloudProvider)&&(identical(other.isAbuser, _this.isAbuser) || other.isAbuser == _this.isAbuser)&&(identical(other.isAttacker, _this.isAttacker) || other.isAttacker == _this.isAttacker)&&(identical(other.isThreat, _this.isThreat) || other.isThreat == _this.isThreat)&&(identical(other.isAnonymous, _this.isAnonymous) || other.isAnonymous == _this.isAnonymous)&&(identical(other.isBogon, _this.isBogon) || other.isBogon == _this.isBogon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DklyIpInfo;
  return Object.hashAll([runtimeType,_this.ip,_this.ipType,_this.hostname,_this.asn,_this.organization,_this.connectionType,_this.connectionDomain,_this.route,_this.companyName,_this.companyDomain,_this.companyType,_this.carrierName,_this.carrierMcc,_this.carrierMnc,_this.continentCode,_this.continentName,_this.countryCode,_this.countryName,_this.countryEmoji,_this.regionCode,_this.regionName,_this.city,_this.postal,_this.latitude,_this.longitude,_this.inEu,_this.timeZoneId,_this.timeZoneAbbreviation,_this.timeZoneOffset,_this.inDaylightSaving,_this.currencyCode,_this.currencyName,_this.currencySymbol,_this.hasSecurityData,_this.isVpn,_this.isProxy,_this.isTor,_this.isTorExit,_this.isRelay,_this.isCloudProvider,_this.isAbuser,_this.isAttacker,_this.isThreat,_this.isAnonymous,_this.isBogon]);
}

@override
String toString() {
  final _this = this as DklyIpInfo;
  return 'DklyIpInfo(ip: ${_this.ip}, ipType: ${_this.ipType}, hostname: ${_this.hostname}, asn: ${_this.asn}, organization: ${_this.organization}, connectionType: ${_this.connectionType}, connectionDomain: ${_this.connectionDomain}, route: ${_this.route}, companyName: ${_this.companyName}, companyDomain: ${_this.companyDomain}, companyType: ${_this.companyType}, carrierName: ${_this.carrierName}, carrierMcc: ${_this.carrierMcc}, carrierMnc: ${_this.carrierMnc}, continentCode: ${_this.continentCode}, continentName: ${_this.continentName}, countryCode: ${_this.countryCode}, countryName: ${_this.countryName}, countryEmoji: ${_this.countryEmoji}, regionCode: ${_this.regionCode}, regionName: ${_this.regionName}, city: ${_this.city}, postal: ${_this.postal}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, inEu: ${_this.inEu}, timeZoneId: ${_this.timeZoneId}, timeZoneAbbreviation: ${_this.timeZoneAbbreviation}, timeZoneOffset: ${_this.timeZoneOffset}, inDaylightSaving: ${_this.inDaylightSaving}, currencyCode: ${_this.currencyCode}, currencyName: ${_this.currencyName}, currencySymbol: ${_this.currencySymbol}, hasSecurityData: ${_this.hasSecurityData}, isVpn: ${_this.isVpn}, isProxy: ${_this.isProxy}, isTor: ${_this.isTor}, isTorExit: ${_this.isTorExit}, isRelay: ${_this.isRelay}, isCloudProvider: ${_this.isCloudProvider}, isAbuser: ${_this.isAbuser}, isAttacker: ${_this.isAttacker}, isThreat: ${_this.isThreat}, isAnonymous: ${_this.isAnonymous}, isBogon: ${_this.isBogon})';
}


}

/// @nodoc
abstract mixin class $DklyIpInfoCopyWith<$Res>  {
  factory $DklyIpInfoCopyWith(DklyIpInfo value, $Res Function(DklyIpInfo) _then) = _$DklyIpInfoCopyWithImpl;
@useResult
$Res call({
 String ip, String? ipType, String? hostname, int? asn, String? organization, String? connectionType, String? connectionDomain, String? route, String? companyName, String? companyDomain, String? companyType, String? carrierName, String? carrierMcc, String? carrierMnc, String? continentCode, String? continentName, String? countryCode, String? countryName, String? countryEmoji, String? regionCode, String? regionName, String? city, String? postal, double? latitude, double? longitude, bool inEu, String? timeZoneId, String? timeZoneAbbreviation, int? timeZoneOffset, bool inDaylightSaving, String? currencyCode, String? currencyName, String? currencySymbol, bool hasSecurityData, bool isVpn, bool isProxy, bool isTor, bool isTorExit, bool isRelay, bool isCloudProvider, bool isAbuser, bool isAttacker, bool isThreat, bool isAnonymous, bool isBogon
});




}
/// @nodoc
class _$DklyIpInfoCopyWithImpl<$Res>
    implements $DklyIpInfoCopyWith<$Res> {
  _$DklyIpInfoCopyWithImpl(this._self, this._then);

  final DklyIpInfo _self;
  final $Res Function(DklyIpInfo) _then;

/// Create a copy of DklyIpInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ip = null,Object? ipType = freezed,Object? hostname = freezed,Object? asn = freezed,Object? organization = freezed,Object? connectionType = freezed,Object? connectionDomain = freezed,Object? route = freezed,Object? companyName = freezed,Object? companyDomain = freezed,Object? companyType = freezed,Object? carrierName = freezed,Object? carrierMcc = freezed,Object? carrierMnc = freezed,Object? continentCode = freezed,Object? continentName = freezed,Object? countryCode = freezed,Object? countryName = freezed,Object? countryEmoji = freezed,Object? regionCode = freezed,Object? regionName = freezed,Object? city = freezed,Object? postal = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? inEu = null,Object? timeZoneId = freezed,Object? timeZoneAbbreviation = freezed,Object? timeZoneOffset = freezed,Object? inDaylightSaving = null,Object? currencyCode = freezed,Object? currencyName = freezed,Object? currencySymbol = freezed,Object? hasSecurityData = null,Object? isVpn = null,Object? isProxy = null,Object? isTor = null,Object? isTorExit = null,Object? isRelay = null,Object? isCloudProvider = null,Object? isAbuser = null,Object? isAttacker = null,Object? isThreat = null,Object? isAnonymous = null,Object? isBogon = null,}) {
  return _then(DklyIpInfo(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,ipType: freezed == ipType ? _self.ipType : ipType // ignore: cast_nullable_to_non_nullable
as String?,hostname: freezed == hostname ? _self.hostname : hostname // ignore: cast_nullable_to_non_nullable
as String?,asn: freezed == asn ? _self.asn : asn // ignore: cast_nullable_to_non_nullable
as int?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,connectionType: freezed == connectionType ? _self.connectionType : connectionType // ignore: cast_nullable_to_non_nullable
as String?,connectionDomain: freezed == connectionDomain ? _self.connectionDomain : connectionDomain // ignore: cast_nullable_to_non_nullable
as String?,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,companyDomain: freezed == companyDomain ? _self.companyDomain : companyDomain // ignore: cast_nullable_to_non_nullable
as String?,companyType: freezed == companyType ? _self.companyType : companyType // ignore: cast_nullable_to_non_nullable
as String?,carrierName: freezed == carrierName ? _self.carrierName : carrierName // ignore: cast_nullable_to_non_nullable
as String?,carrierMcc: freezed == carrierMcc ? _self.carrierMcc : carrierMcc // ignore: cast_nullable_to_non_nullable
as String?,carrierMnc: freezed == carrierMnc ? _self.carrierMnc : carrierMnc // ignore: cast_nullable_to_non_nullable
as String?,continentCode: freezed == continentCode ? _self.continentCode : continentCode // ignore: cast_nullable_to_non_nullable
as String?,continentName: freezed == continentName ? _self.continentName : continentName // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,countryName: freezed == countryName ? _self.countryName : countryName // ignore: cast_nullable_to_non_nullable
as String?,countryEmoji: freezed == countryEmoji ? _self.countryEmoji : countryEmoji // ignore: cast_nullable_to_non_nullable
as String?,regionCode: freezed == regionCode ? _self.regionCode : regionCode // ignore: cast_nullable_to_non_nullable
as String?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,postal: freezed == postal ? _self.postal : postal // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,inEu: null == inEu ? _self.inEu : inEu // ignore: cast_nullable_to_non_nullable
as bool,timeZoneId: freezed == timeZoneId ? _self.timeZoneId : timeZoneId // ignore: cast_nullable_to_non_nullable
as String?,timeZoneAbbreviation: freezed == timeZoneAbbreviation ? _self.timeZoneAbbreviation : timeZoneAbbreviation // ignore: cast_nullable_to_non_nullable
as String?,timeZoneOffset: freezed == timeZoneOffset ? _self.timeZoneOffset : timeZoneOffset // ignore: cast_nullable_to_non_nullable
as int?,inDaylightSaving: null == inDaylightSaving ? _self.inDaylightSaving : inDaylightSaving // ignore: cast_nullable_to_non_nullable
as bool,currencyCode: freezed == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String?,currencyName: freezed == currencyName ? _self.currencyName : currencyName // ignore: cast_nullable_to_non_nullable
as String?,currencySymbol: freezed == currencySymbol ? _self.currencySymbol : currencySymbol // ignore: cast_nullable_to_non_nullable
as String?,hasSecurityData: null == hasSecurityData ? _self.hasSecurityData : hasSecurityData // ignore: cast_nullable_to_non_nullable
as bool,isVpn: null == isVpn ? _self.isVpn : isVpn // ignore: cast_nullable_to_non_nullable
as bool,isProxy: null == isProxy ? _self.isProxy : isProxy // ignore: cast_nullable_to_non_nullable
as bool,isTor: null == isTor ? _self.isTor : isTor // ignore: cast_nullable_to_non_nullable
as bool,isTorExit: null == isTorExit ? _self.isTorExit : isTorExit // ignore: cast_nullable_to_non_nullable
as bool,isRelay: null == isRelay ? _self.isRelay : isRelay // ignore: cast_nullable_to_non_nullable
as bool,isCloudProvider: null == isCloudProvider ? _self.isCloudProvider : isCloudProvider // ignore: cast_nullable_to_non_nullable
as bool,isAbuser: null == isAbuser ? _self.isAbuser : isAbuser // ignore: cast_nullable_to_non_nullable
as bool,isAttacker: null == isAttacker ? _self.isAttacker : isAttacker // ignore: cast_nullable_to_non_nullable
as bool,isThreat: null == isThreat ? _self.isThreat : isThreat // ignore: cast_nullable_to_non_nullable
as bool,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,isBogon: null == isBogon ? _self.isBogon : isBogon // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DklyIpInfo].
extension DklyIpInfoPatterns on DklyIpInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DklyIpInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DklyIpInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DklyIpInfo value)  $default,){
final _that = this;
switch (_that) {
case _DklyIpInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DklyIpInfo value)?  $default,){
final _that = this;
switch (_that) {
case _DklyIpInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ip,  String? ipType,  String? hostname,  int? asn,  String? organization,  String? connectionType,  String? connectionDomain,  String? route,  String? companyName,  String? companyDomain,  String? companyType,  String? carrierName,  String? carrierMcc,  String? carrierMnc,  String? continentCode,  String? continentName,  String? countryCode,  String? countryName,  String? countryEmoji,  String? regionCode,  String? regionName,  String? city,  String? postal,  double? latitude,  double? longitude,  bool inEu,  String? timeZoneId,  String? timeZoneAbbreviation,  int? timeZoneOffset,  bool inDaylightSaving,  String? currencyCode,  String? currencyName,  String? currencySymbol,  bool hasSecurityData,  bool isVpn,  bool isProxy,  bool isTor,  bool isTorExit,  bool isRelay,  bool isCloudProvider,  bool isAbuser,  bool isAttacker,  bool isThreat,  bool isAnonymous,  bool isBogon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DklyIpInfo() when $default != null:
return $default(_that.ip,_that.ipType,_that.hostname,_that.asn,_that.organization,_that.connectionType,_that.connectionDomain,_that.route,_that.companyName,_that.companyDomain,_that.companyType,_that.carrierName,_that.carrierMcc,_that.carrierMnc,_that.continentCode,_that.continentName,_that.countryCode,_that.countryName,_that.countryEmoji,_that.regionCode,_that.regionName,_that.city,_that.postal,_that.latitude,_that.longitude,_that.inEu,_that.timeZoneId,_that.timeZoneAbbreviation,_that.timeZoneOffset,_that.inDaylightSaving,_that.currencyCode,_that.currencyName,_that.currencySymbol,_that.hasSecurityData,_that.isVpn,_that.isProxy,_that.isTor,_that.isTorExit,_that.isRelay,_that.isCloudProvider,_that.isAbuser,_that.isAttacker,_that.isThreat,_that.isAnonymous,_that.isBogon);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ip,  String? ipType,  String? hostname,  int? asn,  String? organization,  String? connectionType,  String? connectionDomain,  String? route,  String? companyName,  String? companyDomain,  String? companyType,  String? carrierName,  String? carrierMcc,  String? carrierMnc,  String? continentCode,  String? continentName,  String? countryCode,  String? countryName,  String? countryEmoji,  String? regionCode,  String? regionName,  String? city,  String? postal,  double? latitude,  double? longitude,  bool inEu,  String? timeZoneId,  String? timeZoneAbbreviation,  int? timeZoneOffset,  bool inDaylightSaving,  String? currencyCode,  String? currencyName,  String? currencySymbol,  bool hasSecurityData,  bool isVpn,  bool isProxy,  bool isTor,  bool isTorExit,  bool isRelay,  bool isCloudProvider,  bool isAbuser,  bool isAttacker,  bool isThreat,  bool isAnonymous,  bool isBogon)  $default,) {final _that = this;
switch (_that) {
case _DklyIpInfo():
return $default(_that.ip,_that.ipType,_that.hostname,_that.asn,_that.organization,_that.connectionType,_that.connectionDomain,_that.route,_that.companyName,_that.companyDomain,_that.companyType,_that.carrierName,_that.carrierMcc,_that.carrierMnc,_that.continentCode,_that.continentName,_that.countryCode,_that.countryName,_that.countryEmoji,_that.regionCode,_that.regionName,_that.city,_that.postal,_that.latitude,_that.longitude,_that.inEu,_that.timeZoneId,_that.timeZoneAbbreviation,_that.timeZoneOffset,_that.inDaylightSaving,_that.currencyCode,_that.currencyName,_that.currencySymbol,_that.hasSecurityData,_that.isVpn,_that.isProxy,_that.isTor,_that.isTorExit,_that.isRelay,_that.isCloudProvider,_that.isAbuser,_that.isAttacker,_that.isThreat,_that.isAnonymous,_that.isBogon);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ip,  String? ipType,  String? hostname,  int? asn,  String? organization,  String? connectionType,  String? connectionDomain,  String? route,  String? companyName,  String? companyDomain,  String? companyType,  String? carrierName,  String? carrierMcc,  String? carrierMnc,  String? continentCode,  String? continentName,  String? countryCode,  String? countryName,  String? countryEmoji,  String? regionCode,  String? regionName,  String? city,  String? postal,  double? latitude,  double? longitude,  bool inEu,  String? timeZoneId,  String? timeZoneAbbreviation,  int? timeZoneOffset,  bool inDaylightSaving,  String? currencyCode,  String? currencyName,  String? currencySymbol,  bool hasSecurityData,  bool isVpn,  bool isProxy,  bool isTor,  bool isTorExit,  bool isRelay,  bool isCloudProvider,  bool isAbuser,  bool isAttacker,  bool isThreat,  bool isAnonymous,  bool isBogon)?  $default,) {final _that = this;
switch (_that) {
case _DklyIpInfo() when $default != null:
return $default(_that.ip,_that.ipType,_that.hostname,_that.asn,_that.organization,_that.connectionType,_that.connectionDomain,_that.route,_that.companyName,_that.companyDomain,_that.companyType,_that.carrierName,_that.carrierMcc,_that.carrierMnc,_that.continentCode,_that.continentName,_that.countryCode,_that.countryName,_that.countryEmoji,_that.regionCode,_that.regionName,_that.city,_that.postal,_that.latitude,_that.longitude,_that.inEu,_that.timeZoneId,_that.timeZoneAbbreviation,_that.timeZoneOffset,_that.inDaylightSaving,_that.currencyCode,_that.currencyName,_that.currencySymbol,_that.hasSecurityData,_that.isVpn,_that.isProxy,_that.isTor,_that.isTorExit,_that.isRelay,_that.isCloudProvider,_that.isAbuser,_that.isAttacker,_that.isThreat,_that.isAnonymous,_that.isBogon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DklyIpInfo implements DklyIpInfo {
  const _DklyIpInfo({required this.ip, this.ipType, this.hostname, this.asn, this.organization, this.connectionType, this.connectionDomain, this.route, this.companyName, this.companyDomain, this.companyType, this.carrierName, this.carrierMcc, this.carrierMnc, this.continentCode, this.continentName, this.countryCode, this.countryName, this.countryEmoji, this.regionCode, this.regionName, this.city, this.postal, this.latitude, this.longitude, this.inEu = false, this.timeZoneId, this.timeZoneAbbreviation, this.timeZoneOffset, this.inDaylightSaving = false, this.currencyCode, this.currencyName, this.currencySymbol, this.hasSecurityData = false, this.isVpn = false, this.isProxy = false, this.isTor = false, this.isTorExit = false, this.isRelay = false, this.isCloudProvider = false, this.isAbuser = false, this.isAttacker = false, this.isThreat = false, this.isAnonymous = false, this.isBogon = false});
  factory _DklyIpInfo.fromJson(Map<String, dynamic> json) => _$DklyIpInfoFromJson(json);

@override final  String ip;
@override final  String? ipType;
@override final  String? hostname;
@override final  int? asn;
@override final  String? organization;
@override final  String? connectionType;
@override final  String? connectionDomain;
@override final  String? route;
@override final  String? companyName;
@override final  String? companyDomain;
@override final  String? companyType;
@override final  String? carrierName;
@override final  String? carrierMcc;
@override final  String? carrierMnc;
@override final  String? continentCode;
@override final  String? continentName;
@override final  String? countryCode;
@override final  String? countryName;
@override final  String? countryEmoji;
@override final  String? regionCode;
@override final  String? regionName;
@override final  String? city;
@override final  String? postal;
@override final  double? latitude;
@override final  double? longitude;
@override@JsonKey() final  bool inEu;
@override final  String? timeZoneId;
@override final  String? timeZoneAbbreviation;
@override final  int? timeZoneOffset;
@override@JsonKey() final  bool inDaylightSaving;
@override final  String? currencyCode;
@override final  String? currencyName;
@override final  String? currencySymbol;
@override@JsonKey() final  bool hasSecurityData;
@override@JsonKey() final  bool isVpn;
@override@JsonKey() final  bool isProxy;
@override@JsonKey() final  bool isTor;
@override@JsonKey() final  bool isTorExit;
@override@JsonKey() final  bool isRelay;
@override@JsonKey() final  bool isCloudProvider;
@override@JsonKey() final  bool isAbuser;
@override@JsonKey() final  bool isAttacker;
@override@JsonKey() final  bool isThreat;
@override@JsonKey() final  bool isAnonymous;
@override@JsonKey() final  bool isBogon;

/// Create a copy of DklyIpInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DklyIpInfoCopyWith<_DklyIpInfo> get copyWith => __$DklyIpInfoCopyWithImpl<_DklyIpInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DklyIpInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DklyIpInfo&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.ipType, ipType) || other.ipType == ipType)&&(identical(other.hostname, hostname) || other.hostname == hostname)&&(identical(other.asn, asn) || other.asn == asn)&&(identical(other.organization, organization) || other.organization == organization)&&(identical(other.connectionType, connectionType) || other.connectionType == connectionType)&&(identical(other.connectionDomain, connectionDomain) || other.connectionDomain == connectionDomain)&&(identical(other.route, route) || other.route == route)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.companyDomain, companyDomain) || other.companyDomain == companyDomain)&&(identical(other.companyType, companyType) || other.companyType == companyType)&&(identical(other.carrierName, carrierName) || other.carrierName == carrierName)&&(identical(other.carrierMcc, carrierMcc) || other.carrierMcc == carrierMcc)&&(identical(other.carrierMnc, carrierMnc) || other.carrierMnc == carrierMnc)&&(identical(other.continentCode, continentCode) || other.continentCode == continentCode)&&(identical(other.continentName, continentName) || other.continentName == continentName)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.countryName, countryName) || other.countryName == countryName)&&(identical(other.countryEmoji, countryEmoji) || other.countryEmoji == countryEmoji)&&(identical(other.regionCode, regionCode) || other.regionCode == regionCode)&&(identical(other.regionName, regionName) || other.regionName == regionName)&&(identical(other.city, city) || other.city == city)&&(identical(other.postal, postal) || other.postal == postal)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.inEu, inEu) || other.inEu == inEu)&&(identical(other.timeZoneId, timeZoneId) || other.timeZoneId == timeZoneId)&&(identical(other.timeZoneAbbreviation, timeZoneAbbreviation) || other.timeZoneAbbreviation == timeZoneAbbreviation)&&(identical(other.timeZoneOffset, timeZoneOffset) || other.timeZoneOffset == timeZoneOffset)&&(identical(other.inDaylightSaving, inDaylightSaving) || other.inDaylightSaving == inDaylightSaving)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.currencyName, currencyName) || other.currencyName == currencyName)&&(identical(other.currencySymbol, currencySymbol) || other.currencySymbol == currencySymbol)&&(identical(other.hasSecurityData, hasSecurityData) || other.hasSecurityData == hasSecurityData)&&(identical(other.isVpn, isVpn) || other.isVpn == isVpn)&&(identical(other.isProxy, isProxy) || other.isProxy == isProxy)&&(identical(other.isTor, isTor) || other.isTor == isTor)&&(identical(other.isTorExit, isTorExit) || other.isTorExit == isTorExit)&&(identical(other.isRelay, isRelay) || other.isRelay == isRelay)&&(identical(other.isCloudProvider, isCloudProvider) || other.isCloudProvider == isCloudProvider)&&(identical(other.isAbuser, isAbuser) || other.isAbuser == isAbuser)&&(identical(other.isAttacker, isAttacker) || other.isAttacker == isAttacker)&&(identical(other.isThreat, isThreat) || other.isThreat == isThreat)&&(identical(other.isAnonymous, isAnonymous) || other.isAnonymous == isAnonymous)&&(identical(other.isBogon, isBogon) || other.isBogon == isBogon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,ip,ipType,hostname,asn,organization,connectionType,connectionDomain,route,companyName,companyDomain,companyType,carrierName,carrierMcc,carrierMnc,continentCode,continentName,countryCode,countryName,countryEmoji,regionCode,regionName,city,postal,latitude,longitude,inEu,timeZoneId,timeZoneAbbreviation,timeZoneOffset,inDaylightSaving,currencyCode,currencyName,currencySymbol,hasSecurityData,isVpn,isProxy,isTor,isTorExit,isRelay,isCloudProvider,isAbuser,isAttacker,isThreat,isAnonymous,isBogon]);
}

@override
String toString() {
    return 'DklyIpInfo(ip: $ip, ipType: $ipType, hostname: $hostname, asn: $asn, organization: $organization, connectionType: $connectionType, connectionDomain: $connectionDomain, route: $route, companyName: $companyName, companyDomain: $companyDomain, companyType: $companyType, carrierName: $carrierName, carrierMcc: $carrierMcc, carrierMnc: $carrierMnc, continentCode: $continentCode, continentName: $continentName, countryCode: $countryCode, countryName: $countryName, countryEmoji: $countryEmoji, regionCode: $regionCode, regionName: $regionName, city: $city, postal: $postal, latitude: $latitude, longitude: $longitude, inEu: $inEu, timeZoneId: $timeZoneId, timeZoneAbbreviation: $timeZoneAbbreviation, timeZoneOffset: $timeZoneOffset, inDaylightSaving: $inDaylightSaving, currencyCode: $currencyCode, currencyName: $currencyName, currencySymbol: $currencySymbol, hasSecurityData: $hasSecurityData, isVpn: $isVpn, isProxy: $isProxy, isTor: $isTor, isTorExit: $isTorExit, isRelay: $isRelay, isCloudProvider: $isCloudProvider, isAbuser: $isAbuser, isAttacker: $isAttacker, isThreat: $isThreat, isAnonymous: $isAnonymous, isBogon: $isBogon)';
}


}

/// @nodoc
abstract mixin class _$DklyIpInfoCopyWith<$Res> implements $DklyIpInfoCopyWith<$Res> {
  factory _$DklyIpInfoCopyWith(_DklyIpInfo value, $Res Function(_DklyIpInfo) _then) = __$DklyIpInfoCopyWithImpl;
@override @useResult
$Res call({
 String ip, String? ipType, String? hostname, int? asn, String? organization, String? connectionType, String? connectionDomain, String? route, String? companyName, String? companyDomain, String? companyType, String? carrierName, String? carrierMcc, String? carrierMnc, String? continentCode, String? continentName, String? countryCode, String? countryName, String? countryEmoji, String? regionCode, String? regionName, String? city, String? postal, double? latitude, double? longitude, bool inEu, String? timeZoneId, String? timeZoneAbbreviation, int? timeZoneOffset, bool inDaylightSaving, String? currencyCode, String? currencyName, String? currencySymbol, bool hasSecurityData, bool isVpn, bool isProxy, bool isTor, bool isTorExit, bool isRelay, bool isCloudProvider, bool isAbuser, bool isAttacker, bool isThreat, bool isAnonymous, bool isBogon
});




}
/// @nodoc
class __$DklyIpInfoCopyWithImpl<$Res>
    implements _$DklyIpInfoCopyWith<$Res> {
  __$DklyIpInfoCopyWithImpl(this._self, this._then);

  final _DklyIpInfo _self;
  final $Res Function(_DklyIpInfo) _then;

/// Create a copy of DklyIpInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ip = null,Object? ipType = freezed,Object? hostname = freezed,Object? asn = freezed,Object? organization = freezed,Object? connectionType = freezed,Object? connectionDomain = freezed,Object? route = freezed,Object? companyName = freezed,Object? companyDomain = freezed,Object? companyType = freezed,Object? carrierName = freezed,Object? carrierMcc = freezed,Object? carrierMnc = freezed,Object? continentCode = freezed,Object? continentName = freezed,Object? countryCode = freezed,Object? countryName = freezed,Object? countryEmoji = freezed,Object? regionCode = freezed,Object? regionName = freezed,Object? city = freezed,Object? postal = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? inEu = null,Object? timeZoneId = freezed,Object? timeZoneAbbreviation = freezed,Object? timeZoneOffset = freezed,Object? inDaylightSaving = null,Object? currencyCode = freezed,Object? currencyName = freezed,Object? currencySymbol = freezed,Object? hasSecurityData = null,Object? isVpn = null,Object? isProxy = null,Object? isTor = null,Object? isTorExit = null,Object? isRelay = null,Object? isCloudProvider = null,Object? isAbuser = null,Object? isAttacker = null,Object? isThreat = null,Object? isAnonymous = null,Object? isBogon = null,}) {
  return _then(_DklyIpInfo(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,ipType: freezed == ipType ? _self.ipType : ipType // ignore: cast_nullable_to_non_nullable
as String?,hostname: freezed == hostname ? _self.hostname : hostname // ignore: cast_nullable_to_non_nullable
as String?,asn: freezed == asn ? _self.asn : asn // ignore: cast_nullable_to_non_nullable
as int?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,connectionType: freezed == connectionType ? _self.connectionType : connectionType // ignore: cast_nullable_to_non_nullable
as String?,connectionDomain: freezed == connectionDomain ? _self.connectionDomain : connectionDomain // ignore: cast_nullable_to_non_nullable
as String?,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,companyDomain: freezed == companyDomain ? _self.companyDomain : companyDomain // ignore: cast_nullable_to_non_nullable
as String?,companyType: freezed == companyType ? _self.companyType : companyType // ignore: cast_nullable_to_non_nullable
as String?,carrierName: freezed == carrierName ? _self.carrierName : carrierName // ignore: cast_nullable_to_non_nullable
as String?,carrierMcc: freezed == carrierMcc ? _self.carrierMcc : carrierMcc // ignore: cast_nullable_to_non_nullable
as String?,carrierMnc: freezed == carrierMnc ? _self.carrierMnc : carrierMnc // ignore: cast_nullable_to_non_nullable
as String?,continentCode: freezed == continentCode ? _self.continentCode : continentCode // ignore: cast_nullable_to_non_nullable
as String?,continentName: freezed == continentName ? _self.continentName : continentName // ignore: cast_nullable_to_non_nullable
as String?,countryCode: freezed == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String?,countryName: freezed == countryName ? _self.countryName : countryName // ignore: cast_nullable_to_non_nullable
as String?,countryEmoji: freezed == countryEmoji ? _self.countryEmoji : countryEmoji // ignore: cast_nullable_to_non_nullable
as String?,regionCode: freezed == regionCode ? _self.regionCode : regionCode // ignore: cast_nullable_to_non_nullable
as String?,regionName: freezed == regionName ? _self.regionName : regionName // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,postal: freezed == postal ? _self.postal : postal // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,inEu: null == inEu ? _self.inEu : inEu // ignore: cast_nullable_to_non_nullable
as bool,timeZoneId: freezed == timeZoneId ? _self.timeZoneId : timeZoneId // ignore: cast_nullable_to_non_nullable
as String?,timeZoneAbbreviation: freezed == timeZoneAbbreviation ? _self.timeZoneAbbreviation : timeZoneAbbreviation // ignore: cast_nullable_to_non_nullable
as String?,timeZoneOffset: freezed == timeZoneOffset ? _self.timeZoneOffset : timeZoneOffset // ignore: cast_nullable_to_non_nullable
as int?,inDaylightSaving: null == inDaylightSaving ? _self.inDaylightSaving : inDaylightSaving // ignore: cast_nullable_to_non_nullable
as bool,currencyCode: freezed == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String?,currencyName: freezed == currencyName ? _self.currencyName : currencyName // ignore: cast_nullable_to_non_nullable
as String?,currencySymbol: freezed == currencySymbol ? _self.currencySymbol : currencySymbol // ignore: cast_nullable_to_non_nullable
as String?,hasSecurityData: null == hasSecurityData ? _self.hasSecurityData : hasSecurityData // ignore: cast_nullable_to_non_nullable
as bool,isVpn: null == isVpn ? _self.isVpn : isVpn // ignore: cast_nullable_to_non_nullable
as bool,isProxy: null == isProxy ? _self.isProxy : isProxy // ignore: cast_nullable_to_non_nullable
as bool,isTor: null == isTor ? _self.isTor : isTor // ignore: cast_nullable_to_non_nullable
as bool,isTorExit: null == isTorExit ? _self.isTorExit : isTorExit // ignore: cast_nullable_to_non_nullable
as bool,isRelay: null == isRelay ? _self.isRelay : isRelay // ignore: cast_nullable_to_non_nullable
as bool,isCloudProvider: null == isCloudProvider ? _self.isCloudProvider : isCloudProvider // ignore: cast_nullable_to_non_nullable
as bool,isAbuser: null == isAbuser ? _self.isAbuser : isAbuser // ignore: cast_nullable_to_non_nullable
as bool,isAttacker: null == isAttacker ? _self.isAttacker : isAttacker // ignore: cast_nullable_to_non_nullable
as bool,isThreat: null == isThreat ? _self.isThreat : isThreat // ignore: cast_nullable_to_non_nullable
as bool,isAnonymous: null == isAnonymous ? _self.isAnonymous : isAnonymous // ignore: cast_nullable_to_non_nullable
as bool,isBogon: null == isBogon ? _self.isBogon : isBogon // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
