// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserPreferences {

 bool get onboardingCompleted; DifficultyLevel get englishLevel; int get dailyWordGoal; LearningGoal get primaryGoal; List<String> get interestCategoryIds; ThemePreference get themePreference; ColorPalettePreset get colorPalette; CardStylePreset get cardStyle; CornerStylePreset get cornerStyle; TypographyStylePreset get typographyStyle; IconPackPreset get iconPack; IconMotionPreset get iconMotion; HighlightStylePreset get highlightStyle; NavBarStylePreset get navBarStyle; VisualPlateVariant get visualPlateVariant; bool get notificationsEnabled; int get reminderHour; int get reminderMinute;
/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesCopyWith<UserPreferences> get copyWith => _$UserPreferencesCopyWithImpl<UserPreferences>(this as UserPreferences, _$identity);

  /// Serializes this UserPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferences&&(identical(other.onboardingCompleted, onboardingCompleted) || other.onboardingCompleted == onboardingCompleted)&&(identical(other.englishLevel, englishLevel) || other.englishLevel == englishLevel)&&(identical(other.dailyWordGoal, dailyWordGoal) || other.dailyWordGoal == dailyWordGoal)&&(identical(other.primaryGoal, primaryGoal) || other.primaryGoal == primaryGoal)&&const DeepCollectionEquality().equals(other.interestCategoryIds, interestCategoryIds)&&(identical(other.themePreference, themePreference) || other.themePreference == themePreference)&&(identical(other.colorPalette, colorPalette) || other.colorPalette == colorPalette)&&(identical(other.cardStyle, cardStyle) || other.cardStyle == cardStyle)&&(identical(other.cornerStyle, cornerStyle) || other.cornerStyle == cornerStyle)&&(identical(other.typographyStyle, typographyStyle) || other.typographyStyle == typographyStyle)&&(identical(other.iconPack, iconPack) || other.iconPack == iconPack)&&(identical(other.iconMotion, iconMotion) || other.iconMotion == iconMotion)&&(identical(other.highlightStyle, highlightStyle) || other.highlightStyle == highlightStyle)&&(identical(other.navBarStyle, navBarStyle) || other.navBarStyle == navBarStyle)&&(identical(other.visualPlateVariant, visualPlateVariant) || other.visualPlateVariant == visualPlateVariant)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.reminderHour, reminderHour) || other.reminderHour == reminderHour)&&(identical(other.reminderMinute, reminderMinute) || other.reminderMinute == reminderMinute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,onboardingCompleted,englishLevel,dailyWordGoal,primaryGoal,const DeepCollectionEquality().hash(interestCategoryIds),themePreference,colorPalette,cardStyle,cornerStyle,typographyStyle,iconPack,iconMotion,highlightStyle,navBarStyle,visualPlateVariant,notificationsEnabled,reminderHour,reminderMinute);

@override
String toString() {
  return 'UserPreferences(onboardingCompleted: $onboardingCompleted, englishLevel: $englishLevel, dailyWordGoal: $dailyWordGoal, primaryGoal: $primaryGoal, interestCategoryIds: $interestCategoryIds, themePreference: $themePreference, colorPalette: $colorPalette, cardStyle: $cardStyle, cornerStyle: $cornerStyle, typographyStyle: $typographyStyle, iconPack: $iconPack, iconMotion: $iconMotion, highlightStyle: $highlightStyle, navBarStyle: $navBarStyle, visualPlateVariant: $visualPlateVariant, notificationsEnabled: $notificationsEnabled, reminderHour: $reminderHour, reminderMinute: $reminderMinute)';
}


}

/// @nodoc
abstract mixin class $UserPreferencesCopyWith<$Res>  {
  factory $UserPreferencesCopyWith(UserPreferences value, $Res Function(UserPreferences) _then) = _$UserPreferencesCopyWithImpl;
@useResult
$Res call({
 bool onboardingCompleted, DifficultyLevel englishLevel, int dailyWordGoal, LearningGoal primaryGoal, List<String> interestCategoryIds, ThemePreference themePreference, ColorPalettePreset colorPalette, CardStylePreset cardStyle, CornerStylePreset cornerStyle, TypographyStylePreset typographyStyle, IconPackPreset iconPack, IconMotionPreset iconMotion, HighlightStylePreset highlightStyle, NavBarStylePreset navBarStyle, VisualPlateVariant visualPlateVariant, bool notificationsEnabled, int reminderHour, int reminderMinute
});




}
/// @nodoc
class _$UserPreferencesCopyWithImpl<$Res>
    implements $UserPreferencesCopyWith<$Res> {
  _$UserPreferencesCopyWithImpl(this._self, this._then);

  final UserPreferences _self;
  final $Res Function(UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? onboardingCompleted = null,Object? englishLevel = null,Object? dailyWordGoal = null,Object? primaryGoal = null,Object? interestCategoryIds = null,Object? themePreference = null,Object? colorPalette = null,Object? cardStyle = null,Object? cornerStyle = null,Object? typographyStyle = null,Object? iconPack = null,Object? iconMotion = null,Object? highlightStyle = null,Object? navBarStyle = null,Object? visualPlateVariant = null,Object? notificationsEnabled = null,Object? reminderHour = null,Object? reminderMinute = null,}) {
  return _then(_self.copyWith(
onboardingCompleted: null == onboardingCompleted ? _self.onboardingCompleted : onboardingCompleted // ignore: cast_nullable_to_non_nullable
as bool,englishLevel: null == englishLevel ? _self.englishLevel : englishLevel // ignore: cast_nullable_to_non_nullable
as DifficultyLevel,dailyWordGoal: null == dailyWordGoal ? _self.dailyWordGoal : dailyWordGoal // ignore: cast_nullable_to_non_nullable
as int,primaryGoal: null == primaryGoal ? _self.primaryGoal : primaryGoal // ignore: cast_nullable_to_non_nullable
as LearningGoal,interestCategoryIds: null == interestCategoryIds ? _self.interestCategoryIds : interestCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,themePreference: null == themePreference ? _self.themePreference : themePreference // ignore: cast_nullable_to_non_nullable
as ThemePreference,colorPalette: null == colorPalette ? _self.colorPalette : colorPalette // ignore: cast_nullable_to_non_nullable
as ColorPalettePreset,cardStyle: null == cardStyle ? _self.cardStyle : cardStyle // ignore: cast_nullable_to_non_nullable
as CardStylePreset,cornerStyle: null == cornerStyle ? _self.cornerStyle : cornerStyle // ignore: cast_nullable_to_non_nullable
as CornerStylePreset,typographyStyle: null == typographyStyle ? _self.typographyStyle : typographyStyle // ignore: cast_nullable_to_non_nullable
as TypographyStylePreset,iconPack: null == iconPack ? _self.iconPack : iconPack // ignore: cast_nullable_to_non_nullable
as IconPackPreset,iconMotion: null == iconMotion ? _self.iconMotion : iconMotion // ignore: cast_nullable_to_non_nullable
as IconMotionPreset,highlightStyle: null == highlightStyle ? _self.highlightStyle : highlightStyle // ignore: cast_nullable_to_non_nullable
as HighlightStylePreset,navBarStyle: null == navBarStyle ? _self.navBarStyle : navBarStyle // ignore: cast_nullable_to_non_nullable
as NavBarStylePreset,visualPlateVariant: null == visualPlateVariant ? _self.visualPlateVariant : visualPlateVariant // ignore: cast_nullable_to_non_nullable
as VisualPlateVariant,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderHour: null == reminderHour ? _self.reminderHour : reminderHour // ignore: cast_nullable_to_non_nullable
as int,reminderMinute: null == reminderMinute ? _self.reminderMinute : reminderMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferences].
extension UserPreferencesPatterns on UserPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferences value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool onboardingCompleted,  DifficultyLevel englishLevel,  int dailyWordGoal,  LearningGoal primaryGoal,  List<String> interestCategoryIds,  ThemePreference themePreference,  ColorPalettePreset colorPalette,  CardStylePreset cardStyle,  CornerStylePreset cornerStyle,  TypographyStylePreset typographyStyle,  IconPackPreset iconPack,  IconMotionPreset iconMotion,  HighlightStylePreset highlightStyle,  NavBarStylePreset navBarStyle,  VisualPlateVariant visualPlateVariant,  bool notificationsEnabled,  int reminderHour,  int reminderMinute)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.onboardingCompleted,_that.englishLevel,_that.dailyWordGoal,_that.primaryGoal,_that.interestCategoryIds,_that.themePreference,_that.colorPalette,_that.cardStyle,_that.cornerStyle,_that.typographyStyle,_that.iconPack,_that.iconMotion,_that.highlightStyle,_that.navBarStyle,_that.visualPlateVariant,_that.notificationsEnabled,_that.reminderHour,_that.reminderMinute);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool onboardingCompleted,  DifficultyLevel englishLevel,  int dailyWordGoal,  LearningGoal primaryGoal,  List<String> interestCategoryIds,  ThemePreference themePreference,  ColorPalettePreset colorPalette,  CardStylePreset cardStyle,  CornerStylePreset cornerStyle,  TypographyStylePreset typographyStyle,  IconPackPreset iconPack,  IconMotionPreset iconMotion,  HighlightStylePreset highlightStyle,  NavBarStylePreset navBarStyle,  VisualPlateVariant visualPlateVariant,  bool notificationsEnabled,  int reminderHour,  int reminderMinute)  $default,) {final _that = this;
switch (_that) {
case _UserPreferences():
return $default(_that.onboardingCompleted,_that.englishLevel,_that.dailyWordGoal,_that.primaryGoal,_that.interestCategoryIds,_that.themePreference,_that.colorPalette,_that.cardStyle,_that.cornerStyle,_that.typographyStyle,_that.iconPack,_that.iconMotion,_that.highlightStyle,_that.navBarStyle,_that.visualPlateVariant,_that.notificationsEnabled,_that.reminderHour,_that.reminderMinute);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool onboardingCompleted,  DifficultyLevel englishLevel,  int dailyWordGoal,  LearningGoal primaryGoal,  List<String> interestCategoryIds,  ThemePreference themePreference,  ColorPalettePreset colorPalette,  CardStylePreset cardStyle,  CornerStylePreset cornerStyle,  TypographyStylePreset typographyStyle,  IconPackPreset iconPack,  IconMotionPreset iconMotion,  HighlightStylePreset highlightStyle,  NavBarStylePreset navBarStyle,  VisualPlateVariant visualPlateVariant,  bool notificationsEnabled,  int reminderHour,  int reminderMinute)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferences() when $default != null:
return $default(_that.onboardingCompleted,_that.englishLevel,_that.dailyWordGoal,_that.primaryGoal,_that.interestCategoryIds,_that.themePreference,_that.colorPalette,_that.cardStyle,_that.cornerStyle,_that.typographyStyle,_that.iconPack,_that.iconMotion,_that.highlightStyle,_that.navBarStyle,_that.visualPlateVariant,_that.notificationsEnabled,_that.reminderHour,_that.reminderMinute);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserPreferences implements UserPreferences {
  const _UserPreferences({this.onboardingCompleted = false, this.englishLevel = DifficultyLevel.intermediate, this.dailyWordGoal = 5, this.primaryGoal = LearningGoal.everydayCommunication, final  List<String> interestCategoryIds = const [], this.themePreference = ThemePreference.system, this.colorPalette = ColorPalettePreset.slateEditorial, this.cardStyle = CardStylePreset.tonal, this.cornerStyle = CornerStylePreset.balanced, this.typographyStyle = TypographyStylePreset.editorialSerif, this.iconPack = IconPackPreset.hugeRounded, this.iconMotion = IconMotionPreset.morph, this.highlightStyle = HighlightStylePreset.underline, this.navBarStyle = NavBarStylePreset.frostedGlass, this.visualPlateVariant = VisualPlateVariant.mistyValley, this.notificationsEnabled = false, this.reminderHour = 9, this.reminderMinute = 0}): _interestCategoryIds = interestCategoryIds;
  factory _UserPreferences.fromJson(Map<String, dynamic> json) => _$UserPreferencesFromJson(json);

@override@JsonKey() final  bool onboardingCompleted;
@override@JsonKey() final  DifficultyLevel englishLevel;
@override@JsonKey() final  int dailyWordGoal;
@override@JsonKey() final  LearningGoal primaryGoal;
 final  List<String> _interestCategoryIds;
@override@JsonKey() List<String> get interestCategoryIds {
  if (_interestCategoryIds is EqualUnmodifiableListView) return _interestCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestCategoryIds);
}

@override@JsonKey() final  ThemePreference themePreference;
@override@JsonKey() final  ColorPalettePreset colorPalette;
@override@JsonKey() final  CardStylePreset cardStyle;
@override@JsonKey() final  CornerStylePreset cornerStyle;
@override@JsonKey() final  TypographyStylePreset typographyStyle;
@override@JsonKey() final  IconPackPreset iconPack;
@override@JsonKey() final  IconMotionPreset iconMotion;
@override@JsonKey() final  HighlightStylePreset highlightStyle;
@override@JsonKey() final  NavBarStylePreset navBarStyle;
@override@JsonKey() final  VisualPlateVariant visualPlateVariant;
@override@JsonKey() final  bool notificationsEnabled;
@override@JsonKey() final  int reminderHour;
@override@JsonKey() final  int reminderMinute;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesCopyWith<_UserPreferences> get copyWith => __$UserPreferencesCopyWithImpl<_UserPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferences&&(identical(other.onboardingCompleted, onboardingCompleted) || other.onboardingCompleted == onboardingCompleted)&&(identical(other.englishLevel, englishLevel) || other.englishLevel == englishLevel)&&(identical(other.dailyWordGoal, dailyWordGoal) || other.dailyWordGoal == dailyWordGoal)&&(identical(other.primaryGoal, primaryGoal) || other.primaryGoal == primaryGoal)&&const DeepCollectionEquality().equals(other._interestCategoryIds, _interestCategoryIds)&&(identical(other.themePreference, themePreference) || other.themePreference == themePreference)&&(identical(other.colorPalette, colorPalette) || other.colorPalette == colorPalette)&&(identical(other.cardStyle, cardStyle) || other.cardStyle == cardStyle)&&(identical(other.cornerStyle, cornerStyle) || other.cornerStyle == cornerStyle)&&(identical(other.typographyStyle, typographyStyle) || other.typographyStyle == typographyStyle)&&(identical(other.iconPack, iconPack) || other.iconPack == iconPack)&&(identical(other.iconMotion, iconMotion) || other.iconMotion == iconMotion)&&(identical(other.highlightStyle, highlightStyle) || other.highlightStyle == highlightStyle)&&(identical(other.navBarStyle, navBarStyle) || other.navBarStyle == navBarStyle)&&(identical(other.visualPlateVariant, visualPlateVariant) || other.visualPlateVariant == visualPlateVariant)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.reminderHour, reminderHour) || other.reminderHour == reminderHour)&&(identical(other.reminderMinute, reminderMinute) || other.reminderMinute == reminderMinute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,onboardingCompleted,englishLevel,dailyWordGoal,primaryGoal,const DeepCollectionEquality().hash(_interestCategoryIds),themePreference,colorPalette,cardStyle,cornerStyle,typographyStyle,iconPack,iconMotion,highlightStyle,navBarStyle,visualPlateVariant,notificationsEnabled,reminderHour,reminderMinute);

@override
String toString() {
  return 'UserPreferences(onboardingCompleted: $onboardingCompleted, englishLevel: $englishLevel, dailyWordGoal: $dailyWordGoal, primaryGoal: $primaryGoal, interestCategoryIds: $interestCategoryIds, themePreference: $themePreference, colorPalette: $colorPalette, cardStyle: $cardStyle, cornerStyle: $cornerStyle, typographyStyle: $typographyStyle, iconPack: $iconPack, iconMotion: $iconMotion, highlightStyle: $highlightStyle, navBarStyle: $navBarStyle, visualPlateVariant: $visualPlateVariant, notificationsEnabled: $notificationsEnabled, reminderHour: $reminderHour, reminderMinute: $reminderMinute)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesCopyWith<$Res> implements $UserPreferencesCopyWith<$Res> {
  factory _$UserPreferencesCopyWith(_UserPreferences value, $Res Function(_UserPreferences) _then) = __$UserPreferencesCopyWithImpl;
@override @useResult
$Res call({
 bool onboardingCompleted, DifficultyLevel englishLevel, int dailyWordGoal, LearningGoal primaryGoal, List<String> interestCategoryIds, ThemePreference themePreference, ColorPalettePreset colorPalette, CardStylePreset cardStyle, CornerStylePreset cornerStyle, TypographyStylePreset typographyStyle, IconPackPreset iconPack, IconMotionPreset iconMotion, HighlightStylePreset highlightStyle, NavBarStylePreset navBarStyle, VisualPlateVariant visualPlateVariant, bool notificationsEnabled, int reminderHour, int reminderMinute
});




}
/// @nodoc
class __$UserPreferencesCopyWithImpl<$Res>
    implements _$UserPreferencesCopyWith<$Res> {
  __$UserPreferencesCopyWithImpl(this._self, this._then);

  final _UserPreferences _self;
  final $Res Function(_UserPreferences) _then;

/// Create a copy of UserPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? onboardingCompleted = null,Object? englishLevel = null,Object? dailyWordGoal = null,Object? primaryGoal = null,Object? interestCategoryIds = null,Object? themePreference = null,Object? colorPalette = null,Object? cardStyle = null,Object? cornerStyle = null,Object? typographyStyle = null,Object? iconPack = null,Object? iconMotion = null,Object? highlightStyle = null,Object? navBarStyle = null,Object? visualPlateVariant = null,Object? notificationsEnabled = null,Object? reminderHour = null,Object? reminderMinute = null,}) {
  return _then(_UserPreferences(
onboardingCompleted: null == onboardingCompleted ? _self.onboardingCompleted : onboardingCompleted // ignore: cast_nullable_to_non_nullable
as bool,englishLevel: null == englishLevel ? _self.englishLevel : englishLevel // ignore: cast_nullable_to_non_nullable
as DifficultyLevel,dailyWordGoal: null == dailyWordGoal ? _self.dailyWordGoal : dailyWordGoal // ignore: cast_nullable_to_non_nullable
as int,primaryGoal: null == primaryGoal ? _self.primaryGoal : primaryGoal // ignore: cast_nullable_to_non_nullable
as LearningGoal,interestCategoryIds: null == interestCategoryIds ? _self._interestCategoryIds : interestCategoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,themePreference: null == themePreference ? _self.themePreference : themePreference // ignore: cast_nullable_to_non_nullable
as ThemePreference,colorPalette: null == colorPalette ? _self.colorPalette : colorPalette // ignore: cast_nullable_to_non_nullable
as ColorPalettePreset,cardStyle: null == cardStyle ? _self.cardStyle : cardStyle // ignore: cast_nullable_to_non_nullable
as CardStylePreset,cornerStyle: null == cornerStyle ? _self.cornerStyle : cornerStyle // ignore: cast_nullable_to_non_nullable
as CornerStylePreset,typographyStyle: null == typographyStyle ? _self.typographyStyle : typographyStyle // ignore: cast_nullable_to_non_nullable
as TypographyStylePreset,iconPack: null == iconPack ? _self.iconPack : iconPack // ignore: cast_nullable_to_non_nullable
as IconPackPreset,iconMotion: null == iconMotion ? _self.iconMotion : iconMotion // ignore: cast_nullable_to_non_nullable
as IconMotionPreset,highlightStyle: null == highlightStyle ? _self.highlightStyle : highlightStyle // ignore: cast_nullable_to_non_nullable
as HighlightStylePreset,navBarStyle: null == navBarStyle ? _self.navBarStyle : navBarStyle // ignore: cast_nullable_to_non_nullable
as NavBarStylePreset,visualPlateVariant: null == visualPlateVariant ? _self.visualPlateVariant : visualPlateVariant // ignore: cast_nullable_to_non_nullable
as VisualPlateVariant,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderHour: null == reminderHour ? _self.reminderHour : reminderHour // ignore: cast_nullable_to_non_nullable
as int,reminderMinute: null == reminderMinute ? _self.reminderMinute : reminderMinute // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
