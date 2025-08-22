// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sales_order_position.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SalesOrderPosition {

 String get id; String get productName; int get quantity; double get price;
/// Create a copy of SalesOrderPosition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalesOrderPositionCopyWith<SalesOrderPosition> get copyWith => _$SalesOrderPositionCopyWithImpl<SalesOrderPosition>(this as SalesOrderPosition, _$identity);

  /// Serializes this SalesOrderPosition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalesOrderPosition&&(identical(other.id, id) || other.id == id)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productName,quantity,price);

@override
String toString() {
  return 'SalesOrderPosition(id: $id, productName: $productName, quantity: $quantity, price: $price)';
}


}

/// @nodoc
abstract mixin class $SalesOrderPositionCopyWith<$Res>  {
  factory $SalesOrderPositionCopyWith(SalesOrderPosition value, $Res Function(SalesOrderPosition) _then) = _$SalesOrderPositionCopyWithImpl;
@useResult
$Res call({
 String id, String productName, int quantity, double price
});




}
/// @nodoc
class _$SalesOrderPositionCopyWithImpl<$Res>
    implements $SalesOrderPositionCopyWith<$Res> {
  _$SalesOrderPositionCopyWithImpl(this._self, this._then);

  final SalesOrderPosition _self;
  final $Res Function(SalesOrderPosition) _then;

/// Create a copy of SalesOrderPosition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productName = null,Object? quantity = null,Object? price = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [SalesOrderPosition].
extension SalesOrderPositionPatterns on SalesOrderPosition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalesOrderPosition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalesOrderPosition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalesOrderPosition value)  $default,){
final _that = this;
switch (_that) {
case _SalesOrderPosition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalesOrderPosition value)?  $default,){
final _that = this;
switch (_that) {
case _SalesOrderPosition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String productName,  int quantity,  double price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalesOrderPosition() when $default != null:
return $default(_that.id,_that.productName,_that.quantity,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String productName,  int quantity,  double price)  $default,) {final _that = this;
switch (_that) {
case _SalesOrderPosition():
return $default(_that.id,_that.productName,_that.quantity,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String productName,  int quantity,  double price)?  $default,) {final _that = this;
switch (_that) {
case _SalesOrderPosition() when $default != null:
return $default(_that.id,_that.productName,_that.quantity,_that.price);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SalesOrderPosition implements SalesOrderPosition {
  const _SalesOrderPosition({required this.id, required this.productName, required this.quantity, required this.price});
  factory _SalesOrderPosition.fromJson(Map<String, dynamic> json) => _$SalesOrderPositionFromJson(json);

@override final  String id;
@override final  String productName;
@override final  int quantity;
@override final  double price;

/// Create a copy of SalesOrderPosition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalesOrderPositionCopyWith<_SalesOrderPosition> get copyWith => __$SalesOrderPositionCopyWithImpl<_SalesOrderPosition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalesOrderPositionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalesOrderPosition&&(identical(other.id, id) || other.id == id)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,productName,quantity,price);

@override
String toString() {
  return 'SalesOrderPosition(id: $id, productName: $productName, quantity: $quantity, price: $price)';
}


}

/// @nodoc
abstract mixin class _$SalesOrderPositionCopyWith<$Res> implements $SalesOrderPositionCopyWith<$Res> {
  factory _$SalesOrderPositionCopyWith(_SalesOrderPosition value, $Res Function(_SalesOrderPosition) _then) = __$SalesOrderPositionCopyWithImpl;
@override @useResult
$Res call({
 String id, String productName, int quantity, double price
});




}
/// @nodoc
class __$SalesOrderPositionCopyWithImpl<$Res>
    implements _$SalesOrderPositionCopyWith<$Res> {
  __$SalesOrderPositionCopyWithImpl(this._self, this._then);

  final _SalesOrderPosition _self;
  final $Res Function(_SalesOrderPosition) _then;

/// Create a copy of SalesOrderPosition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productName = null,Object? quantity = null,Object? price = null,}) {
  return _then(_SalesOrderPosition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
