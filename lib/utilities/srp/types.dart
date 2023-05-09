class Session {
  String key;
  String proof;

  Session({required this.key, required this.proof});

  @override
  String toString() {
    return 'Session{key: $key, proof: $proof}';
  }
}

class Ephemeral {
  String public;
  String secret;

  Ephemeral({required this.public, required this.secret});

  @override
  String toString() {
    return 'Ephemeral{public: $public, secret: $secret}';
  }
}
