class UserAccount {
  final String id;
  final String name;
  final String accountNumber;
  final String profilePicPath;
  final double initialBalance;

  UserAccount({
    required this.id,
    required this.name,
    required this.accountNumber,
    required this.profilePicPath,
    required this.initialBalance,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'accountNumber': accountNumber,
    'profilePicPath': profilePicPath,
    'initialBalance': initialBalance,
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'],
      name: json['name'],
      accountNumber: json['accountNumber'],
      profilePicPath: json['profilePicPath'],
      initialBalance: json['initialBalance'],
    );
  }
}
