// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_voice_notes_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetVoiceNotesResponse {
  List<VoiceNote> get notes;

  /// Create a copy of GetVoiceNotesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetVoiceNotesResponseCopyWith<GetVoiceNotesResponse> get copyWith =>
      _$GetVoiceNotesResponseCopyWithImpl<GetVoiceNotesResponse>(
          this as GetVoiceNotesResponse, _$identity);

  /// Serializes this GetVoiceNotesResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetVoiceNotesResponse &&
            const DeepCollectionEquality().equals(other.notes, notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(notes));

  @override
  String toString() {
    return 'GetVoiceNotesResponse(notes: $notes)';
  }
}

/// @nodoc
abstract mixin class $GetVoiceNotesResponseCopyWith<$Res> {
  factory $GetVoiceNotesResponseCopyWith(GetVoiceNotesResponse value,
          $Res Function(GetVoiceNotesResponse) _then) =
      _$GetVoiceNotesResponseCopyWithImpl;
  @useResult
  $Res call({List<VoiceNote> notes});
}

/// @nodoc
class _$GetVoiceNotesResponseCopyWithImpl<$Res>
    implements $GetVoiceNotesResponseCopyWith<$Res> {
  _$GetVoiceNotesResponseCopyWithImpl(this._self, this._then);

  final GetVoiceNotesResponse _self;
  final $Res Function(GetVoiceNotesResponse) _then;

  /// Create a copy of GetVoiceNotesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? notes = null,
  }) {
    return _then(_self.copyWith(
      notes: null == notes
          ? _self.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as List<VoiceNote>,
    ));
  }
}

/// Adds pattern-matching-related methods to [GetVoiceNotesResponse].
extension GetVoiceNotesResponsePatterns on GetVoiceNotesResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_GetVoiceNotesResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_GetVoiceNotesResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_GetVoiceNotesResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(List<VoiceNote> notes)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse() when $default != null:
        return $default(_that.notes);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(List<VoiceNote> notes) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse():
        return $default(_that.notes);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(List<VoiceNote> notes)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GetVoiceNotesResponse() when $default != null:
        return $default(_that.notes);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GetVoiceNotesResponse implements GetVoiceNotesResponse {
  const _GetVoiceNotesResponse({required final List<VoiceNote> notes})
      : _notes = notes;
  factory _GetVoiceNotesResponse.fromJson(Map<String, dynamic> json) =>
      _$GetVoiceNotesResponseFromJson(json);

  final List<VoiceNote> _notes;
  @override
  List<VoiceNote> get notes {
    if (_notes is EqualUnmodifiableListView) return _notes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_notes);
  }

  /// Create a copy of GetVoiceNotesResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GetVoiceNotesResponseCopyWith<_GetVoiceNotesResponse> get copyWith =>
      __$GetVoiceNotesResponseCopyWithImpl<_GetVoiceNotesResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GetVoiceNotesResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GetVoiceNotesResponse &&
            const DeepCollectionEquality().equals(other._notes, _notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_notes));

  @override
  String toString() {
    return 'GetVoiceNotesResponse(notes: $notes)';
  }
}

/// @nodoc
abstract mixin class _$GetVoiceNotesResponseCopyWith<$Res>
    implements $GetVoiceNotesResponseCopyWith<$Res> {
  factory _$GetVoiceNotesResponseCopyWith(_GetVoiceNotesResponse value,
          $Res Function(_GetVoiceNotesResponse) _then) =
      __$GetVoiceNotesResponseCopyWithImpl;
  @override
  @useResult
  $Res call({List<VoiceNote> notes});
}

/// @nodoc
class __$GetVoiceNotesResponseCopyWithImpl<$Res>
    implements _$GetVoiceNotesResponseCopyWith<$Res> {
  __$GetVoiceNotesResponseCopyWithImpl(this._self, this._then);

  final _GetVoiceNotesResponse _self;
  final $Res Function(_GetVoiceNotesResponse) _then;

  /// Create a copy of GetVoiceNotesResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? notes = null,
  }) {
    return _then(_GetVoiceNotesResponse(
      notes: null == notes
          ? _self._notes
          : notes // ignore: cast_nullable_to_non_nullable
              as List<VoiceNote>,
    ));
  }
}

// dart format on
