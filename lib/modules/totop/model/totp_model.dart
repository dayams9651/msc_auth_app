class TotpItem {
  final String issuer;
  final String account;
  final String secret;

  TotpItem({
    required this.issuer,
    required this.account,
    required this.secret,
  });
}