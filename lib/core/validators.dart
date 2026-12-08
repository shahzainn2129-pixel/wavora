abstract final class Validators {
  static String? name(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Enter a name';
    if (s.length > 32) return 'Use 32 characters or fewer';
    return null;
  }

  /// Router addresses must be private LAN IPv4 addresses.
  static String? routerIp(String? v) {
    final parts = (v?.trim() ?? '').split('.').map(int.tryParse).toList();
    if (parts.length != 4 || parts.any((p) => p == null || p < 0 || p > 255)) {
      return 'Enter an address like 192.168.1.1';
    }
    final a = parts[0]!, b = parts[1]!;
    final private = a == 10 || (a == 192 && b == 168) || (a == 172 && b >= 16 && b <= 31);
    return private ? null : 'Enter a local network address';
  }
}
