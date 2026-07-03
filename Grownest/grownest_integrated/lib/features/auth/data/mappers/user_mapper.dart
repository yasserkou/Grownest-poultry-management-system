import '../../domain/entities/user.dart';
import '../models/user_model.dart';

class UserMapper {
  UserMapper._();

  static UserEntity toEntity(UserModel model) => UserEntity(
    id:         model.id,
    email:      model.email,
    phone:      model.phone,
    firstName:  model.firstName,
    lastName:   model.lastName,
    name:       model.name.isNotEmpty
                  ? model.name
                  : '${model.firstName} ${model.lastName}'.trim(),
    role:       model.role,
    isActive:   model.isActive,
    isApproved: model.isApproved,
    createdAt:  model.createdAt,
  );

  static UserEntity fromJson(Map<String, dynamic> json) =>
      toEntity(UserModel.fromJson(json));
}
