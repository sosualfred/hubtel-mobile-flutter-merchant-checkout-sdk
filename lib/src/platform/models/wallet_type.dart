enum WalletType {
  card("card"),
  momo("momo"),
  gratis("hubtel"),
  gMoney("GMoney"),
  zeepay("Zeepay"),
  hubtel("hubtel"),
  bankPay("BankPay");

  const WalletType(this.optionValue);

  final String optionValue;
}
