enum UserRole {
  member,
  chairperson,
  secretary,
  accountant,
  discipline,
  constitution,
  viceChair,
  deputySecretary,
  admin,
}

UserRole roleFromBackendCodes(List<String> roles) {
  if (roles.contains('ADMIN')) return UserRole.admin;
  if (roles.contains('CHAIR')) return UserRole.chairperson;
  if (roles.contains('VICE_CHAIR')) return UserRole.viceChair;
  if (roles.contains('SECRETARY')) return UserRole.secretary;
  if (roles.contains('DEPUTY_SECRETARY')) return UserRole.deputySecretary;
  if (roles.contains('ACCOUNTANT') || roles.contains('DEPUTY_ACCOUNTANT')) {
    return UserRole.accountant;
  }
  if (roles.contains('DISCIPLINE_HEAD') ||
      roles.contains('DEPUTY_DISCIPLINE_HEAD')) {
    return UserRole.discipline;
  }
  if (roles.contains('CONSTITUTION_MINISTER') ||
      roles.contains('DEPUTY_CONSTITUTION_MINISTER')) {
    return UserRole.constitution;
  }
  return UserRole.member;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.role,
    this.approvalPending = false,
    this.phone,
    this.accessToken,
    this.refreshToken,
  });

  final String id;
  final String name;
  final UserRole role;
  final bool approvalPending;
  final String? phone;
  final String? accessToken;
  final String? refreshToken;
}
